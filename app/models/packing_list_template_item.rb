class PackingListTemplateItem < ApplicationRecord
  include PackingItemCategory

  belongs_to :packing_list_template

  validates :name, presence: true, length: { minimum: 1, maximum: 100 }
  validates :quantity, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :optional, inclusion: { in: [ true, false ] }

  scope :ordered, -> { order(:category, :name) }
end
