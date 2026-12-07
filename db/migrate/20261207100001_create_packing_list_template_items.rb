class CreatePackingListTemplateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :packing_list_template_items do |t|
      t.string :name, null: false
      t.integer :quantity, null: false, default: 1
      t.string :category, null: false
      t.boolean :optional, null: false, default: false
      t.references :packing_list_template, null: false, foreign_key: true

      t.timestamps
    end
  end
end
