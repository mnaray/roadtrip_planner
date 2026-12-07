require 'rails_helper'

RSpec.describe "Packing lists and templates", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:road_trip) { create(:road_trip, user: user) }
  let(:template) { create(:packing_list_template, :with_items, user: user) }

  def sign_in_user(user)
    post login_path, params: { username: user.username, password: "password123" }
  end

  before do
    road_trip.add_participant(other_user)
    sign_in_user(user)
  end

  describe 'GET new' do
    it 'offers visible templates only' do
      own = create(:packing_list_template, name: "Own Template", user: user)
      create(:packing_list_template, :public_template, name: "Public Template", user: other_user)
      create(:packing_list_template, name: "Hidden Template", user: other_user)

      get new_road_trip_packing_list_path(road_trip)

      expect(response.body).to include(own.name, "Public Template")
      expect(response.body).not_to include("Hidden Template")
    end
  end

  describe 'POST create with template' do
    it 'creates the list with copied, unpacked items' do
      expect {
        post road_trip_packing_lists_path(road_trip),
             params: { packing_list: { name: "From Template", visibility: "private" }, template_id: template.id }
      }.to change(PackingList, :count).by(1)

      list = PackingList.last
      expect(list.packing_list_items.count).to eq(3)
      expect(list.packing_list_items.pluck(:packed)).to all(be false)
      expect(response).to redirect_to(road_trip_packing_list_path(road_trip, list))
    end

    it 'creates an empty list when no template is selected' do
      post road_trip_packing_lists_path(road_trip), params: { packing_list: { name: "Empty" }, template_id: "" }
      expect(PackingList.last.packing_list_items).to be_empty
    end

    it 'rejects a private template of another user' do
      foreign = create(:packing_list_template, :with_items, user: other_user)

      expect {
        post road_trip_packing_lists_path(road_trip), params: { packing_list: { name: "Steal" }, template_id: foreign.id }
      }.not_to change(PackingList, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'allows a public template of another user' do
      public_template = create(:packing_list_template, :public_template, :with_items, user: other_user)

      post road_trip_packing_lists_path(road_trip), params: { packing_list: { name: "Borrowed" }, template_id: public_template.id }
      expect(PackingList.last.packing_list_items.count).to eq(3)
    end

    it 're-renders the form when the list is invalid' do
      expect {
        post road_trip_packing_lists_path(road_trip), params: { packing_list: { name: "" }, template_id: template.id }
      }.not_to change(PackingListItem, :count)
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'POST save_as_template' do
    let(:list) { create(:packing_list, name: "My List", road_trip: road_trip, user: user) }

    before { create(:packing_list_item, packing_list: list, name: "Tent", category: "tools", packed: true) }

    it 'creates a private template from the list' do
      expect { post save_as_template_road_trip_packing_list_path(road_trip, list) }
        .to change(user.packing_list_templates, :count).by(1)

      new_template = PackingListTemplate.last
      expect(new_template.name).to eq("My List")
      expect(new_template.packing_list_template_items.pluck(:name)).to eq([ "Tent" ])
      expect(response).to redirect_to(packing_list_template_path(new_template))
    end

    it 'lets a participant save a visible public list of another user as their own template' do
      public_list = create(:packing_list, :public_list, road_trip: road_trip, user: other_user)
      expect { post save_as_template_road_trip_packing_list_path(road_trip, public_list) }
        .to change(user.packing_list_templates, :count).by(1)
    end

    it "does not allow saving another user's private list" do
      private_list = create(:packing_list, :private_list, road_trip: road_trip, user: other_user)
      expect { post save_as_template_road_trip_packing_list_path(road_trip, private_list) }
        .not_to change(PackingListTemplate, :count)
    end
  end

  describe 'POST apply_template' do
    let(:list) { create(:packing_list, road_trip: road_trip, user: user) }

    it 'appends template items, skipping duplicates' do
      create(:packing_list_item, packing_list: list, name: "Passport", category: "documents")

      post apply_template_road_trip_packing_list_path(road_trip, list), params: { template_id: template.id }

      expect(list.packing_list_items.count).to eq(3)
      expect(flash[:notice]).to eq("Added 2 items from template \"#{template.name}\".")
    end

    it "does not allow applying to another user's list" do
      public_list = create(:packing_list, :public_list, road_trip: road_trip, user: other_user)

      expect {
        post apply_template_road_trip_packing_list_path(road_trip, public_list), params: { template_id: template.id }
      }.not_to change(PackingListItem, :count)
    end

    it 'rejects templates not visible to the user' do
      foreign = create(:packing_list_template, :with_items, user: other_user)

      expect {
        post apply_template_road_trip_packing_list_path(road_trip, list), params: { template_id: foreign.id }
      }.not_to change(PackingListItem, :count)
      expect(flash[:alert]).to eq("Template not found.")
    end
  end
end
