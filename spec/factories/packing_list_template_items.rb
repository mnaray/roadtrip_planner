FactoryBot.define do
  factory :packing_list_template_item do
    sequence(:name) { |n| "Template Item #{n}" }
    quantity { 1 }
    category { "other" }
    optional { false }
    association :packing_list_template
  end
end
