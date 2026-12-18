class PackingListTemplates::ShowComponent < ApplicationComponent
  def initialize(template:, current_user:)
    @template = template
    @current_user = current_user
    @owner = template.owned_by?(current_user)
  end

  def view_template
    render ApplicationLayout.new(title: @template.name, current_user: @current_user) do
      div class: "max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8" do
        div class: "flex justify-between items-start mb-8" do
          div do
            render Shared::BreadcrumbComponent.new(crumbs: [ [ "Packing List Templates", packing_list_templates_path ], [ @template.name ] ])
            h1(class: "text-3xl font-bold text-gray-900") { @template.name }
            div class: "mt-2 flex items-center space-x-4 text-sm text-gray-600" do
              span { @template.public? ? "Public template" : "Private template" }
              span { "Created by #{@template.user.username}" } unless @owner
              span { "#{@template.total_items_count} items in total" }
            end
            p(class: "mt-2 text-sm text-gray-700") { @template.description } if @template.description.present?
          end

          if @owner
            div class: "flex items-center space-x-3" do
              link_to "Edit", edit_packing_list_template_path(@template),
                      class: "inline-flex items-center px-3 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
              link_to new_packing_list_template_packing_list_template_item_path(@template),
                      class: "inline-flex items-center px-4 py-2 bg-blue-600 text-white text-sm font-medium rounded-md hover:bg-blue-700" do
                svg_icon path_d: "M12 4v16m8-8H4", class: "w-4 h-4 mr-1.5", stroke_linecap: "round", stroke_linejoin: "round", stroke_width: "2"
                span { "Add Item" }
              end
              button_to "Delete", packing_list_template_path(@template),
                        method: :delete,
                        class: "inline-flex items-center px-3 py-2 border border-red-300 text-sm font-medium rounded-md text-red-700 bg-white hover:bg-red-50",
                        data: { turbo_confirm: "Are you sure you want to delete this template? Packing lists created from it are not affected." },
                        form: { class: "inline" }
            end
          else
            link_to "Back to Templates", packing_list_templates_path,
                    class: "inline-flex items-center px-3 py-2 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
          end
        end

        grouped = @template.items_by_category
        if grouped.any?
          div class: "space-y-6" do
            grouped.each { |category, items| render_category(category, items) }
          end
        else
          div class: "bg-white rounded-lg shadow-sm border border-gray-200 p-12 text-center" do
            h3(class: "text-lg font-medium text-gray-900") { "No items yet" }
            p(class: "mt-2 text-sm text-gray-500") { @owner ? "Add your first item to this template." : "This template has no items." }
          end
        end
      end
    end
  end

  private

  def render_category(category, items)
    div class: "bg-white rounded-lg shadow-sm border border-gray-200" do
      div class: "px-6 py-4 border-b border-gray-200" do
        h2(class: "text-lg font-semibold text-gray-900 capitalize") { category }
      end

      items.each_with_index do |item, index|
        div class: "#{index == items.length - 1 ? '' : 'border-b border-gray-200'} px-6 py-4 flex items-center justify-between" do
          div class: "flex items-center space-x-2" do
            span(class: "text-base font-medium #{item.optional? ? 'text-gray-400' : 'text-gray-900'}") { item.name }
            if item.quantity > 1
              span(class: "inline-flex items-center px-2 py-1 text-xs font-medium bg-gray-100 text-gray-800 rounded-full") { "×#{item.quantity}" }
            end
            if item.optional?
              span(class: "inline-flex items-center px-2 py-1 text-xs font-medium bg-yellow-100 text-yellow-800 rounded-full") { "Optional" }
            end
          end

          render_item_actions(item) if @owner
        end
      end
    end
  end

  def render_item_actions(item)
    div class: "flex items-center space-x-2" do
      link_to edit_packing_list_template_packing_list_template_item_path(@template, item),
              class: "inline-flex items-center p-1.5 rounded-md text-gray-400 hover:text-gray-600", aria_label: "Edit #{item.name}" do
        svg_icon path_d: "M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z",
                 class: "w-4 h-4", stroke_linecap: "round", stroke_linejoin: "round", stroke_width: "2"
      end
      button_to packing_list_template_packing_list_template_item_path(@template, item),
                method: :delete,
                class: "inline-flex items-center p-1.5 rounded-md text-gray-400 hover:text-red-600",
                aria_label: "Delete #{item.name}",
                data: { turbo_confirm: "Are you sure you want to delete this item?" },
                form: { class: "inline" } do
        svg_icon path_d: "M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16",
                 class: "w-4 h-4", stroke_linecap: "round", stroke_linejoin: "round", stroke_width: "2"
      end
    end
  end
end
