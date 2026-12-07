module PackingLists
  # Copies all items of a template into a packing list (all unpacked).
  # With skip_duplicates: true, items whose name (case-insensitive) and category
  # already exist in the list are skipped. Returns the number of items added.
  class FromTemplate
    def self.call(...)
      new(...).call
    end

    def initialize(packing_list:, template:, skip_duplicates: false)
      @packing_list = packing_list
      @template = template
      @skip_duplicates = skip_duplicates
    end

    def call
      PackingList.transaction do
        @packing_list.save! if @packing_list.new_record?

        existing = @skip_duplicates ? existing_keys : Set.new
        added = 0

        @template.packing_list_template_items.ordered.each do |item|
          key = item_key(item)
          next if existing.include?(key)

          @packing_list.packing_list_items.create!(
            name: item.name,
            quantity: item.quantity,
            category: item.category,
            optional: item.optional,
            packed: false
          )
          existing << key
          added += 1
        end

        added
      end
    end

    private

    def existing_keys
      @packing_list.packing_list_items.pluck(:name, :category).to_set { |name, category| [ name.strip.downcase, category ] }
    end

    def item_key(item)
      [ item.name.strip.downcase, item.category ]
    end
  end
end
