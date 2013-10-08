class CreateSounds < ActiveRecord::Migration
  def change
    create_table :sounds do |t|
      t.string :for_content
      t.binary :ogg
      t.binary :mp3     
    end
  end
end
