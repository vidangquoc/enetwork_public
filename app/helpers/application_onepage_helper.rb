module ApplicationOnepageHelper
  
  def template_file_paths
    
    template_path = Rails.root.join('app/assets/javascripts/angular_app/templates/').to_s
    
    path_pairs = Dir["#{template_path}**/*"].select do |path|      
      File.file? path
    end
    .map do |path|
      template_id = "templates/#{path.sub(template_path, '').sub(/\..*$/, '')}.html"
      [template_id, path]
    end
    
    Hash[path_pairs]
    
  end
  
end