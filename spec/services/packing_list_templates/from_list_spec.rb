require 'rails_helper'

RSpec.describe PackingListTemplates::FromList do
  let(:owner) { create(:user) }
  let(:saver) { create(:user) }
  let(:road_trip) { create(:road_trip, user: owner) }
  let(:packing_list) { create(:packing_list, :public_list, name: "Beach Trip", road_trip: road_trip, user: owner) }

  before do
    create(:packing_list_item, packing_list: packing_list, name: "Sunscreen", category: "hygiene", quantity: 2, packed: true)
    create(:packing_list_item, packing_list: packing_list, name: "Book", category: "entertainment", optional: true)
  end

  it 'creates a private template for the given user with copied items' do
    template = described_class.call(packing_list: packing_list, user: saver)

    expect(template).to be_persisted
    expect(template.user).to eq(saver)
    expect(template.name).to eq("Beach Trip")
    expect(template).to be_private
    expect(template.packing_list_template_items.order(:name).map { |i| [ i.name, i.category, i.quantity, i.optional ] })
      .to eq([ [ "Book", "entertainment", 1, true ], [ "Sunscreen", "hygiene", 2, false ] ])
  end

  it 'leaves the original list untouched' do
    expect { described_class.call(packing_list: packing_list, user: saver) }
      .not_to change { packing_list.packing_list_items.reload.map(&:attributes) }
  end
end
