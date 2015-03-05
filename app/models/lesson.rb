class Lesson < ActiveRecord::Base
  
  acts_as_paranoid
  auditable
    
  validates :name, {
    :presence => true    
  }
  
  validates :content, {
    :presence => true    
  }
  
  validates :level_id, {
    :presence => true    
  }
  
  belongs_to :level
  has_many :grammar_points
  has_many :points
  has_many :questions, :through => :points
  
  scope :active, -> { where ["active = ?", true] }
  scope :within_level, ->(level_id) { where ["level_id = ?", level_id] }
  scope :position_ascending, -> { order('position ASC') }
  scope :position_greater_than, ->(position) { where ["position > ?", position] }
  
  acts_as_list scope: :level
    
  def next_active
    
    next_active_lesson = Lesson.active.within_level(self.level_id).position_greater_than(self.position).position_ascending.first
    
    if next_active_lesson.nil?
      
      next_level = self.level.next
      
      next_active_lesson =  next_level.first_active_lesson if !next_level.nil?
      
    end
    
    next_active_lesson
    
  end
  
  def highlight_new_words_in_content        
    highlight_words_in_content find_new_words_in_content
  end
  
  def strip_excluded_content
    
    stripped_content = content
    
    open_index = close_index = 0
    
    while open_index and close_index
      open_index = stripped_content.index('[[[')
      close_index = stripped_content.index(']]]')
      stripped_content[open_index, close_index + 3 - open_index] = '' if open_index and close_index
    end
    
    stripped_content
    
  end
  
  def extract_new_words_and_examples_from_content
    result = []
    new_words = find_new_words_in_content
    new_words.each do |word|
      example = content.match(/^.*#{word}.*$/)[0].strip.chomp('.')
      result.push({word: word, example: example})
    end
    result
  end
  
  private
  
  def find_new_words_in_content
    
    new_words = []
    
    words = normalize_content
            .split(/\s+/) # split content by space characters
            .collect{|item| item.sub(/^.*>(?=\w)/,'')} #remove leading html tags from words
            .collect{|item| item.sub(/<.*$/,'')} # remove  trailing html tags from words
            .select {|item| item =~ /^[A-Za-z]+([.,:!?])?$/} # keeps only character containing A-Z,a-z and punctuation characters
            .collect{|item| item.scan(/[A-Za-z]+/).first } # remove punctuation characters from words
            .compact
           
    words.each do |word|
      if Point.find_by_content(word).nil?
        new_words.push(word)
      end    
    end
    
    new_words.map(&:downcase).uniq{|word| word.singularize}
    
  end
  
  def normalize_content    
    content.gsub('&nbsp;',' ')
  end  
  
  def highlight_words_in_content(words)
    highlighted_content = content
    words.each do |word|
      highlighted_content.sub!(/(^|[^A-Za-z<])(#{word})([^A-Za-z>]|$)/i, '\1<i><b>\2</b></i>\3')
    end
    highlighted_content
  end
  
end
