class Compliment < ActiveRecord::Base
  
  validates :from, presence: true
  validates :for_task, presence: true
  validates :for_gender, presence: true
  validates :for_correctness_level, presence: true, if: Proc.new{ |model| ['do_exercise', 'take_test'].include? model.for_task }
  
  FROM = {
    system:     'Hệ thống',
    father:     'Cha',
    mother:     'Mẹ',
    wife:       'Vợ',
    husband:    'Chồng',
    child:      'Con',
    lover:      'Người yêu',
    hater:      'Người bạn ghét'
  }
  
  FOR_TASKS = {
    learn_vocabulary: 'Học từ mới',
    do_exercise:      'Làm bài tập',
    take_test:        'Làm bài kiểm',
    review:           'Ôn tập'
  }
  
  FOR_GENDERS = {
    male: 'Nam',
    female: 'Nữ'
  }
  
  CORRECT_PERCENTAGES = {
    80 => '>= 80%',
    70 => '70% -> 79%',
    0 =>  '0% -> 69%'
  }
  
  CORRECTNESS_LEVELS = {
    1 => 'Very Low',
    2 => 'Low',
    3 => 'High',
    4 => 'Very High'
  }
  
  CORRECTNESS_LEVEL_VALUES = {
    1 =>  (0...65),
    2 =>     (65...CONSTANTS['lesson_test_passing_percent'].to_i),
    3 =>     (CONSTANTS['lesson_test_passing_percent'].to_i...90),
    4 => (90..100)
  }
  
  def self.find_compliment(options)
    
    query = where(
                    for_task: options[:for_task],
                    for_gender: options[:for_gender],
                    from: options[:from]
                  )
    
    if ! options[:for_correctness_percentage].blank?
      
      query = query.where for_correctness_level: Compliment.calculate_correctness_level(options[:for_correctness_percentage].to_i)
      
    end
      
    query = query.order('RAND()')
    
    compliment =  query.first
    
    if !compliment.nil? && !options[:for_correctness_percentage].blank?
      compliment.content = compliment.content.gsub(/\{percent\}/, options[:for_correctness_percentage].to_s)
    end
    
    compliment
    
  end
  
  def self.calculate_correctness_level(correctness_percentage)    
    CORRECTNESS_LEVEL_VALUES.detect{|level, value_range| value_range.include?(correctness_percentage) }[0]
  end
      
end
