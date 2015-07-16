class CommonWord < ActiveRecord::Base
  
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
  
  validates :content, {
    :presence => true
  }
  
  has_many common_word_varieties, dependant: :destroy
  
  def find_type_and_meaning
    
    #url = "http://vdict.com/word?word=#{CGI.escape(self.content)}"
    #web_content = open(url).read || nil
    
    web_content = File.read(Rails.root.join("spec/factories/sample_files/international.html"))
    
    doc = Nokogiri::HTML.parse(web_content)
       
    type_name = doc.css(".phanloai").first.content
    
    self.word_type = convert_type(type_name)
    
    save
    
  end
  
  private
  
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

class << CommonWord
  
  def parse_text(text)
    
    lines = text.split("\n");
    
    lines.each_with_index do |line, index|
      
      words = find_new_words_in_line(line)
      
      words.each do |word|
        
        CommonWord.create content: word, context: [ lines[index-1], line, lines[index+1] ].join("\n")
        
      end 
      
    end
    
  end
  
  private
  
  def find_new_words_in_line(line)
    
    new_words = []
    
    words = line
            .split(/\s+/) # split content by space characters
            .collect{|item| item.sub(/^.*>(?=\w)/,'')} #remove leading html tags from words
            .collect{|item| item.sub(/<.*$/,'')} # remove  trailing html tags from words
            .select {|item| item =~ /^[A-Za-z\-]+([.,:!?])?$/} # keeps only character containing A-Z,a-z and punctuation characters
            .collect{|item| item.scan(/[A-Za-z\-]+/).first } # remove punctuation characters from words
            .collect{|item| item.singularize }
            .compact
           
    words.each do |word|
      if CommonWord.find_by(content:word).nil?
        new_words.push(word)
      end    
    end
    
    new_words.map(&:downcase).uniq{|word| word.singularize}
    
  end
  
end
