module Request
  module JsonHelpers
    def json_response
      @json_response ||= RecursiveOpenStruct.new(JSON.parse(response.body, symbolize_names: true))
    end
  end
end