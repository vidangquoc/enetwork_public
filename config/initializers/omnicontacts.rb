Rails.application.middleware.use OmniContacts::Builder do
  #importer :gmail, "client_id", "client_secret", {:redirect_path => "/oauth2callback", :ssl_ca_file => "/etc/ssl/certs/curl-ca-bundle.crt"}
  #importer :yahoo, "consumer_id", "consumer_secret", {:callback_path => '/callback'}
  #importer :hotmail, "client_id", "client_secret"  
  importer :yahoo, CONSTANTS['yahoo_mail_contacts'][Rails.env]['consumer_id'], CONSTANTS['yahoo_mail_contacts'][Rails.env]['consumer_secret']
  importer :gmail, CONSTANTS['gmail_contacts'][Rails.env]['client_id'], CONSTANTS['gmail_contacts'][Rails.env]['client_secret'], :max_results => 1000
end