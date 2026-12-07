# frozen_string_literal: true

# Breadcrumb navigation. Pass crumbs as [label, path] pairs; the last crumb
# may omit the path and is rendered as the current page.
class Shared::BreadcrumbComponent < ApplicationComponent
  CHEVRON = "M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z"

  def initialize(crumbs:)
    @crumbs = crumbs
  end

  def view_template
    nav class: "flex mb-4", aria_label: "Breadcrumb" do
      ol class: "flex items-center space-x-4" do
        @crumbs.each_with_index do |(label, path), index|
          if index.positive?
            li do
              svg_icon path_d: CHEVRON, class: "w-4 h-4 text-gray-400", fill: "currentColor",
                       fill_rule: "evenodd", clip_rule: "evenodd", viewBox: "0 0 20 20"
            end
          end

          if path
            li { link_to label, path, class: "text-blue-600 hover:text-blue-800 text-sm font-medium" }
          else
            li(class: "text-sm font-medium text-gray-900") { label }
          end
        end
      end
    end
  end
end
