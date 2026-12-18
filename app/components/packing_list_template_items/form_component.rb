class PackingListTemplateItems::FormComponent < ApplicationComponent
  INPUT_CLASS = "w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:ring-blue-500 focus:border-blue-500 sm:text-sm"

  def initialize(template:, item:, current_user:)
    @template = template
    @item = item
    @current_user = current_user
  end

  def view_template
    heading = @item.persisted? ? "Edit Item" : "Add Item"

    render ApplicationLayout.new(title: "#{heading} – #{@template.name}", current_user: @current_user) do
      div class: "max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8" do
        div class: "mb-8" do
          render Shared::BreadcrumbComponent.new(crumbs: [
            [ "Packing List Templates", packing_list_templates_path ],
            [ @template.name, packing_list_template_path(@template) ],
            [ heading ]
          ])
          h1(class: "text-3xl font-bold text-gray-900") { "#{heading} – #{@template.name}" }
        end

        div class: "bg-white rounded-lg shadow-sm border border-gray-200 p-6" do
          form_with model: [ @template, @item ], local: true, class: "space-y-6" do |form|
            div do
              form.label :name, "Item Name", class: "block text-sm font-medium text-gray-700 mb-2"
              form.text_field :name, class: INPUT_CLASS, placeholder: "e.g., Passport, Phone charger...", required: true
              field_error(:name)
            end

            div class: "grid grid-cols-1 md:grid-cols-2 gap-6" do
              div do
                form.label :quantity, "Quantity", class: "block text-sm font-medium text-gray-700 mb-2"
                form.number_field :quantity, class: INPUT_CLASS, min: 1, value: @item.quantity || 1, required: true
                field_error(:quantity)
              end

              div do
                form.label :category, "Category", class: "block text-sm font-medium text-gray-700 mb-2"
                form.select :category, PackingListTemplateItem.category_options,
                            { prompt: "Select a category", selected: @item.category },
                            { class: INPUT_CLASS, required: true }
                field_error(:category)
              end
            end

            div class: "flex items-center" do
              form.check_box :optional, class: "h-4 w-4 text-blue-600 focus:ring-blue-500 border-gray-300 rounded"
              form.label :optional, "Optional item (won't count toward packing progress)", class: "ml-2 block text-sm text-gray-700"
            end

            div class: "flex items-center justify-between pt-4" do
              link_to "Cancel", packing_list_template_path(@template),
                      class: "inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
              form.submit @item.persisted? ? "Update Item" : "Add Item",
                          class: "inline-flex items-center px-4 py-2 bg-blue-600 text-white text-sm font-medium rounded-md hover:bg-blue-700"
            end
          end
        end
      end
    end
  end

  private

  def field_error(field)
    return unless @item.errors[field].any?

    div(class: "mt-1 text-sm text-red-600") { @item.errors[field].first }
  end
end
