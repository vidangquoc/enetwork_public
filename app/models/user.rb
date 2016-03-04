class User < ActiveRecord::Base  
  
  attr_accessor :image_of_beloved_cropping_data, :birthday_day, :birthday_month, :birthday_year, :password, :recovering_password
      
  MONTHS = (1..12).collect {|month| [month, month]}  
  DAYS = (1..31).collect {|day| [day, day] }
  START_YEAR = Time.now.year - 100
  END_YEAR = Time.now.year
  YEAR_RANGE = START_YEAR..END_YEAR
  GENDERS = ['male', 'female']
  STATUSES = {:not_confirmed=>0, :active => 1}
  EMAIL_FORMAT = /\A([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})\z/i
  USER_TYPES = ['normal','tester','new_change_eager']
  
  validates :email, {
    :presence => true,
    :format => {:with => EMAIL_FORMAT },
    :uniqueness => {:case_sensitive => false}
  }
      
  validates :password, {
    :presence => true,
    :length => {:minimum => 5, :maximum => 100},
    :format => {:with =>/\A[\x00-\x7F]*\z/ },
    :confirmation => {on: :update},
    :if => ->(o){o.new_record? or o.password.present? }
  }
  
  validates :gender, {
    :presence => {on: :update},
    :inclusion => {:in => GENDERS, allow_blank: true}
  }
  
  validates :first_name, {
    :presence => true   
  }
  
  validates :last_name, {
    :presence => true  
  }
  
  validates :image_of_beloved, {
    :presence => true, on: :image_of_beloved_uploader
  }
  
  validates :relationship_to_beloved, {
    presence: true, on: :image_of_beloved_uploader
  }
  
  validates :user_type, {
    :inclusion => {:in => USER_TYPES}
  }
  
  has_many :invitations, :foreign_key => 'sender_id'
  #
  has_many :friendships, :dependent => :destroy
  has_many :friends, :through => :friendships
  has_many :inverse_friendships, :class_name => "Friendship", :foreign_key => "friend_id", :dependent => :destroy
  has_many :inverse_friends, :through => :inverse_friendships, :source => :user
  #
  belongs_to :level
  has_many :current_questions, :through => :level, :source => :questions
  #
  has_many :taken_tests, :dependent => :destroy
  #
  has_many :user_points, :autosave => true, :dependent => :destroy
  has_many :points, :through => :user_points
  #
  belongs_to :current_lesson, :class_name => 'Lesson', :foreign_key => 'current_lesson_id'
  #
  has_many :device_keys
  
  scope :best_studying, -> { order('score DESC') }  
  scope :with_ids, ->(ids){ ids.any? ? where(['users.id IN (?)', ids]) : User }
    
  #validate :validate_birthday, :on => :update
       
  before_create :create_confirmation_hash, :set_level, :set_current_lesson
  
  mount_uploader :avatar, AvatarUploader
  mount_uploader :image_of_beloved, ImageOfBelovedUploader
  
  def points_for_review(number_of_points)    
    user_point_ids = user_points.due.limit(number_of_points).map(&:id)
    Point
    .includes(:sound)
    .includes(main_example: [:sound, :grammar_point])
    .includes(first_valid_question: :answers)
    .joins(:user_points)
    .where(['user_points.id IN (?)', user_point_ids])
    .shuffle
  end
  
  def new_points_to_learn(number_of_points = 10)
    
    current_lesson.reload #this line is here to prevent a strange error (current_lesson contains only id and position attributes)
    
    current_syllabus = current_lesson.syllabus
    
    Point
    .includes(:sound)
    .includes(main_example: [:sound, :grammar_point])
    .includes(first_valid_question: :answers)
    .joins(lesson: :syllabus)
    .joins("LEFT OUTER JOIN user_points ON user_points.point_id = points.id AND user_points.user_id = #{self.id}")
    .where(['user_points.point_id IS NULL']) #excludes points already be in user's bag
    .where(['syllabuses.syllabus_order > ? OR (syllabuses.syllabus_order = ? AND lessons.position >= ?)',
            current_syllabus.syllabus_order,
            current_syllabus.syllabus_order,
            current_lesson.position
          ])
    .where(['lessons.active = ?', true])
    .where(['points.is_valid = ?', true])
    .order('syllabuses.syllabus_order ASC, lessons.position ASC, points.position ASC')
    .limit(number_of_points)
    .to_a
    
  end
  
  def can_take_test?
    
    last_failed_test = taken_tests.where(["lesson_id = ?", self.current_lesson_id]).order('created_on desc').first
    
    review_due = has_due_points?
    
    if ! review_due
    
      if last_failed_test.nil?
        true 
      elsif last_failed_test.created_on <= CONSTANTS['allowed_to_retake_test_after'].days.ago.to_date
        true
      else
        :wait
      end
      
    else
      :review_needed
    end
    
  end  
  
  def advance_to_next_active_lesson
    
    next_lesson = self.current_lesson.next_active
    
    if ! next_lesson.nil?
      self.current_lesson = next_lesson      
      self.test_passed_date = Date.today
      self.save
    end
    
  end
    
  def password=(passwd)
    @password = passwd || ''
    self.salt = generate_salt if new_record?
    self.hashed_password = encrypt_password(@password, salt) if !passwd.blank?
  end
  
  def recovering_password=(passwd)
    @recovering_password = passwd || ''    
    self.hashed_recovering_password = encrypt_password(@recovering_password, salt) if !passwd.blank?
  end  
    
  def set_recovering_password(passwd)
    self.recovering_password = passwd
    self.save(validate: false)
  end    
  
  def has_password?(passwd)
    hashed_password == encrypt_password(passwd, self.salt)
  end
  
  def has_recovering_password?(recovering_passwd)
    hashed_recovering_password == encrypt_password(recovering_passwd, self.salt)
  end
  
  def method_missing(method_name, *args, &block)    
    matches = method_name.to_s.match(/^is_status_(.*)\?$/)    
    if matches      
      checked_status = STATUSES[:"#{matches[1]}"]
      raise "#{matches[1]} is not a valid status" if checked_status.nil?
      self.class.class_eval do # define the missing method        
        define_method method_name do
          status == checked_status
        end        
      end
      self.send(method_name) #execute the method and return the result
    else
      super # if method_name does not match patern
    end
  end
  
  def confirm_registration(hash)
    if confirmation_hash_valid?(hash)
      activate
      add_as_friend_of_inviter
      true
    else
      false
    end
  end
  
  def activate    
    update_attribute :status, STATUSES[:active]
  end
    
  def add_points_of_current_lesson
    
    old_level = self.level
    
    added_score, = find_valid_points_and_put_to_bag(current_lesson.points.map(&:id))
    
    action = UserFinishLessonAction.create(
                                            user_id: self.id,
                                            data:{
                                                old_level_id: old_level.id,
                                                new_level_id: self.level.id,
                                                score_change: added_score,
                                                lesson_id: current_lesson.id
                                              }
                                          )
    
    {
      added_score: added_score,
      level_changed: self.level.highest_score <=> old_level.highest_score,
      overcome_friends: action.overcome_friends.map(&:name),
      action_id: action.id
    }
    
  end
  
  def put_points_to_bag(point_ids = [])
    
    old_level = self.level
    
    added_score, valid_ids = find_valid_points_and_put_to_bag(point_ids)
    
    action = UserReviewPointAction.create(
                                            user_id: self.id,
                                            data:{
                                                old_level_id: old_level.id,
                                                new_level_id: self.level.id,
                                                score_change: added_score,
                                                number_of_reviewed_items: valid_ids.count
                                              }
                                          )
    
    {
      added_score: added_score,
      level_changed: self.level.highest_score <=> old_level.highest_score,
      overcome_friends: action.overcome_friends.map(&:name),
      action_id: action.id
    }
    
  end
  
  def has_due_points?
    user_points.due.any?
  end
  
  def top_friends(max=10)    
    ids = friends.select('users.id').map(&:id).push(self.id)
    User.best_studying.with_ids(ids).limit(max)
  end
  
  def send_invitations_to(emails)
       
    existing_members  = User.select('id, email').where(['email IN (?)', emails])
         
    add_users_as_friends existing_members
        
    create_invitations_to_emails( emails - existing_members.map(&:email) )
    
  end
  
  def pick_out_emails_of_friends(emails)
    friends.select('email').map(&:email) & emails
  end
  
  def previous_active_lessons   
    Lesson.joins(:syllabus).where(['syllabuses.syllabus_order < ? OR (syllabuses.syllabus_order=? AND lessons.position <= ? )', current_syllabus_order, current_syllabus_order, current_lesson.position])
  end
  
  def calculate_score(point_ids = [])
    query = user_points
    if point_ids.any?
      query = query.where(point_id: point_ids)
    end
    query.sum("IF(effectively_reviewed_times <= 10, effectively_reviewed_times, 10)")
  end
  
  def process_review(review_data)
    
    old_level = self.level
    score_change = 0
    
    review_data.each_pair do |point_id, reminded_times|
      user_point = user_points.detect{ |point| point.point_id == point_id.to_i }
      score_change += user_point.process_review(reminded_times.to_i)
    end
    
    self.score = self.score + score_change
    
    self.level = Level.get_level_for_score(self.score)
    
    save(validate: false)
    
    action = UserReviewPointAction.create(
                                            user_id: self.id,
                                            data:{
                                                old_level_id: old_level.id,
                                                new_level_id: self.level.id,
                                                score_change: score_change,
                                                number_of_reviewed_items: review_data.length
                                              }
                                          )
    
    Log.bug(review_data) if review_data.length > 7
        
    {
      score_change: score_change,
      level_changed: self.level.highest_score <=> old_level.highest_score,
      overcome_friends: action.overcome_friends.map(&:name),
      action_id: action.id
    }
      
  end
  
  def name
    (if middle_name.present? then middle_name + ' ' + first_name else last_name + ' ' + first_name end).squeeze(' ')
  end
  
  def undue_points_exists_in?(point_ids)
    user_points.undue.where(point_id: point_ids).any?
  end
  
  def friend_add(other_user)
    add_user_as_a_friend(other_user)
  end
  
  def friend_with?(other_user)
    friends.where(:id => other_user.id).any?
  end
  
  def unfriend(other_user)
    transaction do
      friendships.where(friend_id: other_user.id).destroy_all
      inverse_friendships.where(user_id: other_user.id).destroy_all
    end
  end
  
  private
  
  def find_valid_points_and_put_to_bag(point_ids)
    
    built_items = []
    
    valid_ids = Point.joins("LEFT OUTER JOIN user_points ON points.id = user_points.point_id AND user_points.user_id = #{self.id}")
    .where(['user_points.point_id IS NULL'])
    .where(id: point_ids)
    .where(['is_valid =?', true])
    .map(&:id)
      
    valid_ids.each do |point_id|
      user_point = UserPoint.new user_id: self.id, point_id: point_id
      user_point.process_review(0)
      built_items.push user_point
    end
    
    UserPoint.import built_items
    
    added_score = calculate_score(valid_ids)
      
    self.score = self.score + added_score
    
    self.level = Level.get_level_for_score(self.score)
    
    self.current_lesson = Point.find_highest_lesson_in_points(valid_ids) || self.current_lesson
    
    save
    
    [added_score, valid_ids]
    
  end
  
  def current_syllabus_order
    current_lesson.syllabus.syllabus_order
  end
  
  def current_lesson_position(args)
    current_lesson
  end
  
  def create_invitations_to_emails(emails)
    invitations.create(emails.map {|email| {:receiver_email => email} })
  end
  
  def add_users_as_friends(users)
    existing_friend_ids = friendships.map(&:friend_id)
    new_friends         = users.select{|user| ! existing_friend_ids.include?(user.id) }
    new_friends.each do |new_friend|
      add_user_as_a_friend(new_friend)
    end
  end
  
  def add_user_as_a_friend(other_user)
    if ! friend_with?(other_user)
      transaction do
        inverse_friends << other_user
        friends << other_user
      end
    end
  end
  
  def add_as_friend_of_inviter
    inviter = Invitation.find_inviter_for_user(self)    
    if not inviter.nil?    
      add_user_as_a_friend(inviter)
    end
  end
    
  def confirmation_hash_valid?(hash)
    confirmation_hash == hash
  end  
  
  def create_confirmation_hash    
    self.confirmation_hash = Digest::SHA1.hexdigest(email+hashed_password)    
  end
  
  def prepare_birthday
    begin
      unless birthday_year.blank? # in order to avoid Year like 0000
        self.birthday = Date.new(self.birthday_year.to_i, self.birthday_month.to_i, self.birthday_day.to_i)
      end
        rescue ArgumentError
      false
    end
  end  
  
  def validate_birthday
    errors.add(:birthday, "Birthday is invalid") unless prepare_birthday
  end   
  
  def generate_salt    
    seeds =  [(0..9),('a'..'z'),('A'..'Z')].map{|i| i.to_a}.flatten
    (0..15).map{ seeds[rand(seeds.length)]  }.join          
  end
  
  def encrypt_password(passwd, salt)
    Digest::SHA1.hexdigest(passwd+"_"+salt)
  end
    
  def set_level    
    self.level = Level.order('highest_score ASC').first
  end
  
  def set_current_lesson
    self.current_lesson = Lesson.first
  end  
  
  def points_of_current_lesson_added?
    ! self.user_points.select('id').where(["point_id IN (?)", current_lesson.points.map(&:id)]).first.nil?
  end
  
end

class << User
  
  def generate_password
    ( ('a'..'z').to_a.sample(3) + (0..9).to_a.sample(3) ).join('')
  end
  
  def authenticate(email, passwd)    
    user = where(' email = ? ', email).first
    return user if !user.nil? && user.has_password?(passwd)
    nil
  end

  def authenticate_with_salt(id, cookie_salt)
    user = find_by_id(id)
    (user && user.salt == cookie_salt) ? user : nil
  end
  
  def has_recovering_password?(email, passwd)
    user = User.find_by(email: email)
    return !user.nil? && user.has_recovering_password?(passwd)
  end
  
  def authenticate_by_recovering_password(email, passwd)
    user = User.find_by(email: email)
    if !user.nil? && user.has_recovering_password?(passwd)
      user.update_attribute :password, passwd
      return user
    end
  end
  
end

