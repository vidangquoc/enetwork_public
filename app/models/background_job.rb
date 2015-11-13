class BackgroundJob < ActiveRecord::Base
  self.table_name = 'delayed_jobs'
  before_save :not_allow #do not allow creating and updating delayed_jobs via this class
  private
  def not_allow
    return false
  end
end