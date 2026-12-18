# Shared category enum for packing list items and packing list template items,
# so both stay in sync.
module PackingItemCategory
  extend ActiveSupport::Concern

  CATEGORIES = %w[tools clothes hygiene electronics food documents medicine entertainment other].freeze

  included do
    enum :category, CATEGORIES.index_with(&:itself)

    validates :category, presence: true
  end

  class_methods do
    # [label, value] pairs for select fields
    def category_options
      CATEGORIES.map { |category| [ category.humanize, category ] }
    end
  end
end
