module ApplicationOnepageHelper
  
  def template_file_paths
    
    template_path = Rails.root.join('app/assets/templates/').to_s
    
    path_pairs = Dir["#{template_path}**/*"].select do |path|      
      File.file? path
    end
    .map do |path|
      [path.sub(template_path, '').sub(/\..*$/, ''), path]
    end
    
    Hash[path_pairs]
    
  end
  
end