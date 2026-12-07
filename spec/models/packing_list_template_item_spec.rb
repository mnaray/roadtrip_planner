require 'rails_helper'

RSpec.describe PackingListTemplateItem, type: :model do
  it 'is valid with valid attributes' do
    expect(build(:packing_list_template_item)).to be_valid
  end

  it 'requires a name of at most 100 characters' do
    expect(build(:packing_list_template_item, name: "")).not_to be_valid
    expect(build(:packing_list_template_item, name: "a" * 101)).not_to be_valid
  end

  it 'requires a positive integer quantity' do
    expect(build(:packing_list_template_item, quantity: 0)).not_to be_valid
    expect(build(:packing_list_template_item, quantity: 1.5)).not_to be_valid
  end

  it 'requires a category' do
    expect(build(:packing_list_template_item, category: nil)).not_to be_valid
  end

  it 'rejects unknown categories' do
    expect { build(:packing_list_template_item, category: "weapons") }.to raise_error(ArgumentError)
  end

  it 'defaults to quantity 1 and not optional' do
    item = described_class.new
    expect(item.quantity).to eq(1)
    expect(item.optional).to be false
  end

  it 'shares its categories with packing list items' do
    expect(described_class.categories).to eq(PackingListItem.categories)
    expect(described_class.category_options).to include([ "Documents", "documents" ])
  end
end
