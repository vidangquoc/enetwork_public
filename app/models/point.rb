class Point < ActiveRecord::Base
  
  acts_as_list scope: :lesson  
    
  POINT_TYPES = {
    n:      'Danh Từ', # Noun
    v:      'Động Từ', # Verb
    adv:    'Trạng Từ', # Adverb
    adj:    'Tính Từ', # Adjective
    prep:   'Giới Từ', # Preposition
    exp:    'Thành Ngữ', # Expression
    prn:    'Danh Từ Riêng', # Proper Name
    pron:   'Đại Từ', # Pronoun
    dadj:   'Tính Từ Chỉ Định', # Demonstrative Adjective
    art:    'Mạo Từ', # Article
    conj:   'Liên Từ', # Conjunction
    interj: 'Thán Từ', # Interjection
  }
  
  validates :content, {
    :presence => true
  }
  
  validates :lesson_id, {
    :presence => true
  }
  
  validates :meaning, {
    :presence => true
  }
  
  validates :point_type, {
    :presence => true
  }
  
  belongs_to :lesson
  belongs_to :sound
  belongs_to :sound2, :class_name => 'Sound', :foreign_key => 'sound2_id'
  belongs_to :main_example, :class_name => 'Example', :foreign_key => 'main_example_id'
  
  has_many :questions, dependent: :destroy  
  has_many :examples, dependent: :destroy
  has_many :user_points, dependent: :destroy  
  has_many :variations, class_name: 'WordVariation', dependent: :destroy
  has_many :valid_questions, -> {where :is_valid => true}, :class_name => 'Question'
  has_one :first_example, :class_name => 'Example', :foreign_key => 'point_id'
  has_one :first_valid_question, -> {where is_valid: true}, class_name: 'Question', foreign_key: 'point_id'
  
  accepts_nested_attributes_for :main_example
  
  scope :includes_for_review, -> { includes(:sound).includes(main_example: [:sound, :grammar_point]).includes(first_valid_question: :answers) }
  
  mount_uploader :image, PointImageUploader
    
  after_save :update_sound, :update_pronunciation, :touch_lesson
  
  after_update :check_if_main_example_changed, :check_if_position_changed
  
  def random_example()
    examples.sample
  end
  
  def self.point_types
    POINT_TYPES.map{|abbriviation, type| [type, abbriviation] }
  end
  
  def update_validity
    
    if !main_example.nil? and valid_questions.any?
      
      update_column :is_valid, true #skip callbacks
      
    else
      
      update_column :is_valid, false #skip callbacks
      
    end
    
  end
  
  private
  
  def update_sound
        
    if content_changed?
      
      previous_sound = Sound.find_by_id(sound_id_was)
      
      find_sound
                
      previous_sound.destroy if previous_sound and ! Point.exists? ['sound_id=?', previous_sound.id]
      
    end  
    
  end
    
  def find_sound
    
    sound = Sound.find_by_for_content(self.content)
    
    if sound.nil?
      sound = Sound.where(['for_content = ? OR for_content = ?', "#{self.content}@1", "#{self.content}@2"]).to_a
      sound = nil if sound.empty?
    end
    
    if sound.instance_of?(Array)
      
      self.update_column('sound_id', sound[0].id) #skip callbacks
      self.update_column('sound2_id', sound[1].id) #skip callbacks
      self.update_column('sound_verified', false) #skip callbacks
      
    elsif ! sound.nil?
           
      self.update_column('sound_id', sound.id) #skip callbacks
      
    else           
      
      new_sound = Sound.create(:for_content => self.content)
      self.update_column('sound_id', new_sound.id) #skip callbacks
      
    end    
  end
  
  def update_pronunciation
    
    if content_changed?
            
      update_columns pronunciation: nil, possible_pronunciations: nil #skip callbacks
      find_pronunciation
      
    end
    
  end
  
  def find_pronunciation
        
    pronunciations = Network::WordPronunciation.fetch_for(self.content)
    
    update_columns pronunciation: pronunciations[:valid_pronunciation], possible_pronunciations: pronunciations[:possible_pronunciations].join(' <-> ') #skip callbacks
    
  end
  handle_asynchronously :find_pronunciation  
  
  def check_if_main_example_changed
       
    if main_example_id_changed?
    
      main_example.find_sound if main_example
      
      update_validity
      
    end
    
  end
  
  def check_if_position_changed
    insert_at position if position_changed?
  end
  
  def touch_lesson
    lesson.update updated_at: DateTime.now if !lesson.nil?
  end
    
end

class << Point
  
  def find_highest_lesson_in_points(point_ids)
    Lesson
    .joins(:points)
    .select("lessons.id, lessons.position")
    .where(['points.id IN (?)', point_ids])
    .order('lessons.position DESC')
    .first    
  end
  
  def get_by_ids(ids)
    Point.where(id:ids).sort_by{|point| ids.index(point.id)}
  end
  
  def is_word?(string)
    (/^(?=[a-z])([a-z_\-]*)[a-z]$/ =~ string) ? true : false
  end
  
  def is_phase?(string)
    ! is_word?(string)
  end  
  
end