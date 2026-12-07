class PackingListTemplates::FormComponent < ApplicationComponent
  INPUT_CLASS = "w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:ring-blue-500 focus:border-blue-500 sm:text-sm"

  def initialize(template:, current_user:)
    @template = template
    @current_user = current_user
  end

  def view_template
    heading = @template.persisted? ? "Edit Template" : "New Template"

    render ApplicationLayout.new(title: heading, current_user: @current_user) do
      div class: "max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8" do
        div class: "mb-8" do
          crumbs = [ [ "Packing List Templates", packing_list_templates_path ] ]
          crumbs << [ @template.name_was, packing_list_template_path(@template) ] if @template.persisted?
          crumbs << [ heading ]
          render Shared::BreadcrumbComponent.new(crumbs: crumbs)
          h1(class: "text-3xl font-bold text-gray-900") { heading }
        end

        div class: "bg-white rounded-lg shadow-sm border border-gray-200 p-6" do
          form_with model: @template, local: true, class: "space-y-6" do |form|
            div do
              form.label :name, "Template Name", class: "block text-sm font-medium text-gray-700 mb-2"
              form.text_field :name, class: INPUT_CLASS, placeholder: "e.g., Weekend Trip Essentials", required: true
              field_error(:name)
            end

            div do
              form.label :description, "Description (optional)", class: "block text-sm font-medium text-gray-700 mb-2"
              form.text_area :description, class: INPUT_CLASS, rows: 3
              field_error(:description)
            end

            render Shared::VisibilityToggleComponent.new(
              form: form,
              private_description: "Only you can see and use this template",
              public_description: "All users can see and use this template (only you can edit it)"
            )

            div class: "flex items-center justify-between pt-4" do
              link_to "Cancel", @template.persisted? ? packing_list_template_path(@template) : packing_list_templates_path,
                      class: "inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
              form.submit @template.persisted? ? "Update Template" : "Create Template",
                          class: "inline-flex items-center px-4 py-2 bg-blue-600 text-white text-sm font-medium rounded-md hover:bg-blue-700"
            end
          end
        end
      end
    end
  end

  private

  def field_error(field)
    return unless @template.errors[field].any?

    div(class: "mt-1 text-sm text-red-600") { @template.errors[field].first }
  end
end
