class PackingListTemplates::IndexComponent < ApplicationComponent
  def initialize(own_templates:, public_templates:, current_user:)
    @own_templates = own_templates
    @public_templates = public_templates
    @current_user = current_user
  end

  def view_template
    render ApplicationLayout.new(title: "Packing List Templates", current_user: @current_user) do
      div class: "max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8" do
        div class: "flex justify-between items-start mb-8" do
          div do
            render Shared::BreadcrumbComponent.new(crumbs: [ [ "My Road Trips", road_trips_path ], [ "Packing List Templates" ] ])
            h1(class: "text-3xl font-bold text-gray-900") { "Packing List Templates" }
            p class: "mt-2 text-sm text-gray-600" do
              "Reusable packing lists you can start new lists from."
            end
          end

          link_to new_packing_list_template_path,
                  class: "inline-flex items-center px-4 py-2 bg-blue-600 text-white text-sm font-medium rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2" do
            svg_icon path_d: "M12 4v16m8-8H4", class: "w-4 h-4 mr-1.5", stroke_linecap: "round", stroke_linejoin: "round", stroke_width: "2"
            span { "New Template" }
          end
        end

        render_section("My Templates", @own_templates, empty_text: "You have no templates yet. Create one, or save an existing packing list as a template.")
        render_section("Public Templates by Others", @public_templates, empty_text: "No public templates from other users yet.")
      end
    end
  end

  private

  def render_section(title, templates, empty_text:)
    div class: "bg-white rounded-lg shadow-sm border border-gray-200 mb-8" do
      div class: "px-6 py-4 border-b border-gray-200" do
        h2(class: "text-lg font-semibold text-gray-900") { title }
      end

      if templates.empty?
        p(class: "px-6 py-8 text-sm text-gray-500 text-center") { empty_text }
      else
        templates.each_with_index do |template, index|
          render_row(template, index == templates.length - 1)
        end
      end
    end
  end

  def render_row(template, is_last)
    div class: "#{is_last ? '' : 'border-b border-gray-200'} px-6 py-4 flex items-center justify-between" do
      div do
        link_to template.name, packing_list_template_path(template), class: "text-base font-medium text-blue-600 hover:text-blue-800"
        div class: "mt-1 flex items-center space-x-3 text-sm text-gray-500" do
          span { "#{template.packing_list_template_items.size} #{'item'.pluralize(template.packing_list_template_items.size)}" }
          span { template.public? ? "Public" : "Private" }
          span { "by #{template.user.username}" } unless template.owned_by?(@current_user)
        end
        p(class: "mt-1 text-sm text-gray-600") { template.description } if template.description.present?
      end

      if template.owned_by?(@current_user)
        div class: "flex items-center space-x-2" do
          link_to "Edit", edit_packing_list_template_path(template),
                  class: "inline-flex items-center px-3 py-1.5 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50"
          button_to "Delete", packing_list_template_path(template),
                    method: :delete,
                    class: "inline-flex items-center px-3 py-1.5 border border-red-300 text-sm font-medium rounded-md text-red-700 bg-white hover:bg-red-50",
                    data: { turbo_confirm: "Are you sure you want to delete this template? Packing lists created from it are not affected." },
                    form: { class: "inline" }
        end
      end
    end
  end
end
