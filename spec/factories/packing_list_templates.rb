FactoryBot.define do
  factory :packing_list_template do
    sequence(:name) { |n| "Template #{n}" }
    description { "Reusable items" }
    visibility { "private" }
    association :user

    trait :public_template do
      visibility { "public" }
    end

    trait :with_items do
      after(:create) do |template|
        create(:packing_list_template_item, packing_list_template: template, name: "Passport", category: "documents")
        create(:packing_list_template_item, packing_list_template: template, name: "Phone charger", category: "electronics", quantity: 2)
        create(:packing_list_template_item, packing_list_template: template, name: "Board game", category: "entertainment", optional: true)
      end
    end
  end
end
