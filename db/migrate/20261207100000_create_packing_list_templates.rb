class CreatePackingListTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :packing_list_templates do |t|
      t.string :name, null: false
      t.text :description
      t.string :visibility, null: false, default: "private"
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :packing_list_templates, :visibility
  end
end
