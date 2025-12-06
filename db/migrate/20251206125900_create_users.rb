# User model migration
class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :name
      t.integer :unit_preference, default: 0  # 0 = kg, 1 = lbs
      t.json :preferences, default: {}
      
      t.timestamps
    end
    
    add_index :users, :email, unique: true
  end
end
