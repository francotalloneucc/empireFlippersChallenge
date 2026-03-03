class CreateListings < ActiveRecord::Migration[8.1]
  def change
    create_table :listings do |t|
      t.string :listing_number
      t.decimal :listing_price
      t.string :status
      t.text :summary
      t.string :hubspot_deal_id

      t.timestamps
    end
  end
end
