class PackingListTemplate < ApplicationRecord
  VISIBILITIES = %w[private public].freeze

  belongs_to :user
  has_many :packing_list_template_items, dependent: :destroy

  validates :name, presence: true, length: { minimum: 1, maximum: 100 }
  validates :visibility, presence: true, inclusion: { in: VISIBILITIES }

  # Templates the given user may see and use: their own plus all public ones
  scope :visible_to_user, ->(user) { where(visibility: "public").or(where(user_id: user.id)) }
  scope :ordered, -> { order(:name) }

  def private?
    visibility == "private"
  end

  def public?
    visibility == "public"
  end

  def owned_by?(check_user)
    user_id.present? && user_id == check_user&.id
  end

  def visible_to?(check_user)
    public? || owned_by?(check_user)
  end

  def items_by_category
    packing_list_template_items.sort_by { |item| [ item.category, item.name ] }.group_by(&:category)
  end

  def total_items_count
    packing_list_template_items.sum(&:quantity)
  end
end
