class Lesson < ActiveRecord::Base 
  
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
  
  def the_grammar_point_with_the_less_examples(excluded_grammar_point_ids=[])
    
    query = GrammarPoint
            .joins(:examples)
            .references(:examples)
            .select("grammar_points.id, IF(grammar_points.lesson_id = #{self.id}, 1, 0) AS in_lesson, count(examples.id) AS example_count")
            .group('grammar_points.id')
            .order('in_lesson DESC, example_count ASC')
    
    if excluded_grammar_point_ids.any?
      query = query.where(['grammar_points.id NOT IN (?)', excluded_grammar_point_ids])
    end
    
    grammar_point = query.first      
    
    grammar_point.nil? ? nil : GrammarPoint.find(grammar_point.id)
    
  end
  
end
