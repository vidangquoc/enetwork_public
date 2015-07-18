class CommonWordMeaning < ActiveRecord::Base
  
  TYPES = {
    n:      'Noun',
    prn:    'Proper Name',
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
  
  validates :common_word_id, {
    :presence => true
  }
  
  validates :content, {
    :presence => true
  }
  
  validates :meaning, {
    :presence => true
  }
  
  belongs_to :common_word
  
end

class << CommonWordMeaning
  
  def convert_type(name)
    
    map = {
      "tính từ" => "adj",
      "danh từ" => "n",
      "nội động từ" => "v",
      "ngoại động từ" => "v",
      "động từ" => "v",
      "liên từ" => "conj",
      "giới từ" => "prep",
      "phó từ" => "adv",
      "mạo từ" => "art",
      "đại từ" => "pron"
    }
    
    map[name]
    
  end
  
end
