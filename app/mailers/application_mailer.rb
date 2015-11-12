class ApplicationMailer < ActionMailer::Base
  append_view_path Rails.root.join('app', 'views', 'mailers')
  default from: CONSTANTS['system_email']
  add_template_helper(ApplicationHelper)
end