require 'rails_helper'

RSpec.describe "PackingListTemplates", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  def sign_in_user(user)
    post login_path, params: { username: user.username, password: "password123" }
  end

  context 'when not logged in' do
    it 'redirects to login' do
      get packing_list_templates_path
      expect(response).to redirect_to(login_path)
    end
  end

  context 'when logged in' do
    before { sign_in_user(user) }

    let!(:own_template) { create(:packing_list_template, :with_items, name: "My Essentials", user: user) }
    let!(:other_private) { create(:packing_list_template, name: "Secret Template", user: other_user) }
    let!(:other_public) { create(:packing_list_template, :public_template, :with_items, name: "Shared Template", user: other_user) }

    describe 'GET /packing_list_templates' do
      it 'lists own and public templates but not private templates of others' do
        get packing_list_templates_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("My Essentials", "Shared Template")
        expect(response.body).not_to include("Secret Template")
      end
    end

    describe 'GET /packing_list_templates/:id' do
      it 'shows an own template with edit controls' do
        get packing_list_template_path(own_template)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Passport", "Add Item")
      end

      it 'shows a public template of another user read-only' do
        get packing_list_template_path(other_public)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Passport")
        expect(response.body).not_to include("Add Item")
        expect(response.body).not_to include(edit_packing_list_template_path(other_public))
      end

      it 'does not show a private template of another user' do
        get packing_list_template_path(other_private)

        expect(response).to redirect_to(packing_list_templates_path)
        expect(flash[:alert]).to eq("Template not found.")
      end
    end

    describe 'POST /packing_list_templates' do
      it 'creates a template for the current user' do
        expect {
          post packing_list_templates_path, params: { packing_list_template: { name: "Camping", description: "Tent etc.", visibility: "public" } }
        }.to change(user.packing_list_templates, :count).by(1)

        template = PackingListTemplate.last
        expect(template).to be_public
        expect(response).to redirect_to(packing_list_template_path(template))
      end

      it 'ignores a user_id param' do
        post packing_list_templates_path, params: { packing_list_template: { name: "Sneaky", user_id: other_user.id } }
        expect(PackingListTemplate.last.user).to eq(user)
      end

      it 'renders errors for invalid input' do
        expect {
          post packing_list_templates_path, params: { packing_list_template: { name: "" } }
        }.not_to change(PackingListTemplate, :count)
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    describe 'GET /packing_list_templates/:id/edit' do
      it 'renders for the owner' do
        get edit_packing_list_template_path(own_template)
        expect(response).to have_http_status(:ok)
      end

      it 'redirects non-owners of public templates' do
        get edit_packing_list_template_path(other_public)
        expect(response).to redirect_to(packing_list_templates_path)
        expect(flash[:alert]).to eq("You can only edit your own templates.")
      end
    end

    describe 'PATCH /packing_list_templates/:id' do
      it 'updates an own template' do
        patch packing_list_template_path(own_template), params: { packing_list_template: { name: "Renamed" } }
        expect(own_template.reload.name).to eq("Renamed")
        expect(response).to redirect_to(packing_list_template_path(own_template))
      end

      it 'does not update public templates of others' do
        patch packing_list_template_path(other_public), params: { packing_list_template: { name: "Hijacked" } }
        expect(other_public.reload.name).to eq("Shared Template")
      end

      it 'renders errors for invalid input' do
        patch packing_list_template_path(own_template), params: { packing_list_template: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    describe 'DELETE /packing_list_templates/:id' do
      it 'deletes an own template' do
        expect { delete packing_list_template_path(own_template) }.to change(PackingListTemplate, :count).by(-1)
        expect(response).to redirect_to(packing_list_templates_path)
      end

      it 'does not delete public templates of others' do
        expect { delete packing_list_template_path(other_public) }.not_to change(PackingListTemplate, :count)
      end

      it 'does not affect packing lists created from it' do
        road_trip = create(:road_trip, user: user)
        list = road_trip.packing_lists.build(name: "From template", user: user)
        PackingLists::FromTemplate.call(packing_list: list, template: own_template)

        delete packing_list_template_path(own_template)
        expect(list.packing_list_items.reload.count).to eq(3)
      end
    end

    describe 'template items' do
      let(:item) { own_template.packing_list_template_items.first }
      let(:other_item) { other_public.packing_list_template_items.first }

      it 'adds an item to an own template' do
        expect {
          post packing_list_template_packing_list_template_items_path(own_template),
               params: { packing_list_template_item: { name: "Towel", quantity: 2, category: "hygiene", optional: "1" } }
        }.to change(own_template.packing_list_template_items, :count).by(1)

        new_item = own_template.packing_list_template_items.find_by(name: "Towel")
        expect(new_item.quantity).to eq(2)
        expect(new_item).to be_optional
        expect(response).to redirect_to(packing_list_template_path(own_template))
      end

      it 'renders errors for invalid items' do
        post packing_list_template_packing_list_template_items_path(own_template),
             params: { packing_list_template_item: { name: "", quantity: 0, category: "hygiene" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'renders new and edit forms for the owner' do
        get new_packing_list_template_packing_list_template_item_path(own_template)
        expect(response).to have_http_status(:ok)
        get edit_packing_list_template_packing_list_template_item_path(own_template, item)
        expect(response).to have_http_status(:ok)
      end

      it 'updates and deletes items of an own template' do
        patch packing_list_template_packing_list_template_item_path(own_template, item),
              params: { packing_list_template_item: { name: "Updated" } }
        expect(item.reload.name).to eq("Updated")

        expect {
          delete packing_list_template_packing_list_template_item_path(own_template, item)
        }.to change(PackingListTemplateItem, :count).by(-1)
      end

      it 'does not allow modifying items of templates owned by others' do
        get new_packing_list_template_packing_list_template_item_path(other_public)
        expect(response).to redirect_to(packing_list_templates_path)

        post packing_list_template_packing_list_template_items_path(other_public),
             params: { packing_list_template_item: { name: "Spam", category: "other" } }
        patch packing_list_template_packing_list_template_item_path(other_public, other_item),
              params: { packing_list_template_item: { name: "Hijacked" } }
        delete packing_list_template_packing_list_template_item_path(other_public, other_item)

        expect(other_public.packing_list_template_items.reload.count).to eq(3)
        expect(other_item.reload.name).not_to eq("Hijacked")
      end
    end
  end
end
