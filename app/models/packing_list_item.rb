class PackingListItem < ApplicationRecord
  include PackingItemCategory

  belongs_to :packing_list

  validates :name, presence: true, length: { minimum: 1, maximum: 100 }
  validates :quantity, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :packed, inclusion: { in: [ true, false ] }
  validates :optional, inclusion: { in: [ true, false ] }

  scope :packed, -> { where(packed: true) }
  scope :unpacked, -> { where(packed: false) }
  scope :optional_items, -> { where(optional: true) }
  scope :required_items, -> { where(optional: false) }
  scope :by_category, ->(cat) { where(category: cat) }

  def toggle_packed!
    update!(packed: !packed)
  end
end
