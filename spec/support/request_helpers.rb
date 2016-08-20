module Request
  
  module JsonHelpers
    def json_response
      @json_response ||= RecursiveOpenStruct.new(JSON.parse(response.body, symbolize_names: true))
    end
  end
  
  module HeadersHelpers
    
    def api_header(version)
      request.headers['API_VERSION'] = "#{version}"
    end

    def api_response_format(format = Mime::JSON)
      request.headers['Accept'] = "#{request.headers['Accept']},#{format}"
      request.headers['Content-Type'] = format.to_s
    end
    
  end
  
  module SessionsHelpers
    
    def sign_in(user)
      request.headers['AUTH_TOKEN'] = AuthenticationToken.create_for_user(user.id)
    end
    
  end
  
end