class Point < ActiveRecord::Base
  
  acts_as_paranoid
  acts_as_list scope: :lesson  
    
  POINT_TYPES = {
    n:      'Noun',
    prn:      'Proper Name',
    pron:   'Pronoun',
    adj:    'Adjective',
    art:    'Article',
    v:      'Verb',
    adv:    'Adverb',
    conj:   'Conjunction',
    interj: 'Interjection',
    prep:   'Preposition',
    exp:    'Expression'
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
  
  mount_uploader :image, PointImageUploader
    
  after_save :update_sound, :update_pronunciation, :touch_lesson
  
  after_update :main_example_changed  
  
  class << self
    
    def is_word?(string)
      (/^(?=[a-z])([a-z_\-]*)[a-z]$/ =~ string) ? true : false
    end
    
    def is_phase?(string)
      ! is_word?(string)
    end  
    
  end
  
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
  
  def update_pronunciation
    
    if content_changed?
            
      update_columns pronunciation: nil, possible_pronunciations: nil #skip callbacks
      find_pronunciation
      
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
  
  def find_pronunciation
    
    valid_pronunciation_characters= %w{ˈ ʌ ɑ ː æ e ə ɜ ʳ ɪ i ɒ ɔ ʊ u a o b d f g h j k l m n ŋ p r s ʃ t θ ð v w z ʒ}
    
    pronunciations = []
    url = "http://thefreedictionary.com/#{CGI.escape(self.content)}" 
    web_content = open(url).read || nil
       
    if !web_content.nil?     
      pronunciations = Nokogiri::HTML.parse(web_content).css(".pron").map{|node| node.content.strip.sub('(', '').sub(')', '').gsub(/\s/,'').strip}.uniq
    end
    
    valid_pronunciations = pronunciations.select{|pron| (pron.split('') - valid_pronunciation_characters).length == 0}
    
    if valid_pronunciations.length == 1      
      self.pronunciation = valid_pronunciations.first      
    else
      url = "http://vdict.com/word?word=#{CGI.escape(self.content)}"
      web_content = open(url).read || nil
      vdict_pronunciations = Nokogiri::HTML.parse(web_content).css(".pronounce").map{|node| node.content.strip.gsub('/', '').gsub(/\s/,'').strip}.uniq
      self.pronunciation = vdict_pronunciations.first if vdict_pronunciations.length == 1
    end
    
    self.possible_pronunciations = pronunciations.join(' <-> ')
    
    save
    
  end
  handle_asynchronously :find_pronunciation
  
  def main_example_changed
       
    if main_example_id_changed?
    
      main_example.find_sound if main_example
      
      update_validity
      
    end
    
  end
  
  def touch_lesson
    lesson.update updated_at: DateTime.now if !lesson.nil?
  end
    
end
