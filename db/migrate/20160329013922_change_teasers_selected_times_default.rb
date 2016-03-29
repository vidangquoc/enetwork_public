class ChangeTeasersSelectedTimesDefault < ActiveRecord::Migration
  def up
    change_column_default :friend_teasers, :selected_times, 0
  end
  def down
    change_column_default :friend_teasers, :selected_times, nil
  end
end
