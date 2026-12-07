require 'rails_helper'

RSpec.describe PackingLists::FromTemplate do
  let(:user) { create(:user) }
  let(:road_trip) { create(:road_trip, user: user) }
  let(:template) { create(:packing_list_template, :with_items, user: user) }

  context 'with a new packing list' do
    let(:packing_list) { road_trip.packing_lists.build(name: "Trip list", user: user) }

    it 'saves the list and copies all items unpacked' do
      added = described_class.call(packing_list: packing_list, template: template)

      expect(added).to eq(3)
      expect(packing_list).to be_persisted
      items = packing_list.packing_list_items.order(:name)
      expect(items.map { |i| [ i.name, i.category, i.quantity, i.optional, i.packed ] }).to eq([
        [ "Board game", "entertainment", 1, true, false ],
        [ "Passport", "documents", 1, false, false ],
        [ "Phone charger", "electronics", 2, false, false ]
      ])
    end

    it 'does not link the list to the template' do
      described_class.call(packing_list: packing_list, template: template)
      template.packing_list_template_items.find_by(name: "Passport").update!(name: "ID card")
      template.destroy!

      expect(packing_list.packing_list_items.reload.pluck(:name)).to include("Passport")
    end

    it 'rolls back everything when an item cannot be copied' do
      allow(packing_list.packing_list_items).to receive(:create!).and_raise(ActiveRecord::RecordInvalid)

      expect {
        described_class.call(packing_list: packing_list, template: template) rescue nil
      }.not_to change(PackingList, :count)
    end
  end

  context 'with an existing list and skip_duplicates' do
    let(:packing_list) { create(:packing_list, road_trip: road_trip, user: user) }

    before do
      create(:packing_list_item, packing_list: packing_list, name: "passport ", category: "documents", packed: true)
      create(:packing_list_item, packing_list: packing_list, name: "Phone charger", category: "other")
    end

    it 'skips items with the same name and category' do
      added = described_class.call(packing_list: packing_list, template: template, skip_duplicates: true)

      expect(added).to eq(2)
      expect(packing_list.packing_list_items.count).to eq(4)
      expect(packing_list.packing_list_items.where(category: "documents").count).to eq(1)
    end
  end
end
