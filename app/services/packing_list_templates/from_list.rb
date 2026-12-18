module PackingListTemplates
  # Creates a private template owned by `user` from an existing packing list,
  # copying its name and items (packing state is not copied).
  class FromList
    def self.call(...)
      new(...).call
    end

    def initialize(packing_list:, user:)
      @packing_list = packing_list
      @user = user
    end

    def call
      PackingListTemplate.transaction do
        template = @user.packing_list_templates.create!(
          name: @packing_list.name,
          visibility: "private"
        )

        @packing_list.packing_list_items.order(:category, :name).each do |item|
          template.packing_list_template_items.create!(
            name: item.name,
            quantity: item.quantity,
            category: item.category,
            optional: item.optional
          )
        end

        template
      end
    end
  end
end
