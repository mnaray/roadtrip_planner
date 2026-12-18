class PackingLists::NewComponent < ApplicationComponent
  def initialize(road_trip:, packing_list:, current_user:, templates: [], selected_template_id: nil)
    @road_trip = road_trip
    @packing_list = packing_list
    @current_user = current_user
    @templates = templates
    @selected_template_id = selected_template_id
  end

  def view_template
    render ApplicationLayout.new(title: "New Packing List", current_user: @current_user) do
      div class: "max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8" do
        # Header
        div class: "mb-8" do
          # Breadcrumb
          nav class: "flex mb-4", aria_label: "Breadcrumb" do
            ol class: "flex items-center space-x-4" do
              li do
                link_to road_trips_path, class: "text-blue-600 hover:text-blue-800 text-sm font-medium" do
                  "My Road Trips"
                end
              end
              li do
                svg_icon path_d: "M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z",
                         class: "w-4 h-4 text-gray-400",
                         fill: "currentColor",
                         fill_rule: "evenodd",
                         clip_rule: "evenodd",
                         viewBox: "0 0 20 20"
              end
              li do
                link_to road_trip_path(@road_trip), class: "text-blue-600 hover:text-blue-800 text-sm font-medium" do
                  @road_trip.name
                end
              end
              li do
                svg_icon path_d: "M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z",
                         class: "w-4 h-4 text-gray-400",
                         fill: "currentColor",
                         fill_rule: "evenodd",
                         clip_rule: "evenodd",
                         viewBox: "0 0 20 20"
              end
              li do
                link_to road_trip_packing_lists_path(@road_trip), class: "text-blue-600 hover:text-blue-800 text-sm font-medium" do
                  "Packing Lists"
                end
              end
              li do
                svg_icon path_d: "M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z",
                         class: "w-4 h-4 text-gray-400",
                         fill: "currentColor",
                         fill_rule: "evenodd",
                         clip_rule: "evenodd",
                         viewBox: "0 0 20 20"
              end
              li class: "text-sm font-medium text-gray-900" do
                "New Packing List"
              end
            end
          end

          h1 class: "text-3xl font-bold text-gray-900" do
            "Create New Packing List"
          end

          p class: "mt-2 text-sm text-gray-600" do
            "Create a packing list to organize items for your road trip."
          end
        end

        # Form
        div class: "bg-white rounded-lg shadow-sm border border-gray-200 p-6" do
          form_with model: [ @road_trip, @packing_list ], local: true, class: "space-y-6" do |form|
            div do
              form.label :name, class: "block text-sm font-medium text-gray-700 mb-2" do
                "Packing List Name"
              end

              form.text_field :name,
                              class: "w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:ring-blue-500 focus:border-blue-500 sm:text-sm",
                              placeholder: "e.g., Clothes, Electronics, Camping Gear...",
                              required: true

              if @packing_list.errors[:name].any?
                div class: "mt-1 text-sm text-red-600" do
                  @packing_list.errors[:name].first
                end
              end
            end

            if @packing_list.errors[:base].any?
              div class: "text-sm text-red-600" do
                @packing_list.errors[:base].first
              end
            end

            # Optional template to copy items from
            div do
              label for: "template_id", class: "block text-sm font-medium text-gray-700 mb-2" do
                "Start from Template (optional)"
              end

              select name: "template_id", id: "template_id",
                     class: "w-full px-3 py-2 border border-gray-300 rounded-md shadow-sm focus:ring-blue-500 focus:border-blue-500 sm:text-sm" do
                option(value: "") { "No template (empty list)" }
                @templates.each do |template|
                  option(value: template.id, selected: template.id.to_s == @selected_template_id.to_s) do
                    template.owned_by?(@current_user) ? template.name : "#{template.name} (by #{template.user.username})"
                  end
                end
              end

              p class: "mt-1 text-sm text-gray-500" do
                plain "All items from the template are copied into the new list, unpacked. "
                link_to "Manage templates", packing_list_templates_path, class: "text-blue-600 hover:text-blue-800"
              end
            end

            # Visibility toggle
            render Shared::VisibilityToggleComponent.new(
              form: form,
              help_text: "Choose who can see this packing list. Private lists are only visible to you."
            )

            div class: "flex items-center justify-between pt-4" do
              link_to road_trip_packing_lists_path(@road_trip),
                      class: "inline-flex items-center px-4 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2" do
                "Cancel"
              end

              form.submit "Create Packing List",
                          class: "inline-flex items-center px-4 py-2 bg-blue-600 text-white text-sm font-medium rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2 disabled:opacity-50"
            end
          end
        end
      end
    end
  end
end
