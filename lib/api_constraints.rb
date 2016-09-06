class ApiConstraints
  
  def initialize(options)
    @version = options[:version]
    @default = options[:default]
  end

  def matches?(req)
    @default || req.headers['API_VERSION'].to_i == @version
  end
  
end