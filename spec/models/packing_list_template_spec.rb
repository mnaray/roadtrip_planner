require 'rails_helper'

RSpec.describe PackingListTemplate, type: :model do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build(:packing_list_template, user: user)).to be_valid
    end

    it 'requires a name' do
      template = build(:packing_list_template, name: nil)
      expect(template).not_to be_valid
      expect(template.errors[:name]).to include("can't be blank")
    end

    it 'limits name to 100 characters' do
      expect(build(:packing_list_template, name: "a" * 101)).not_to be_valid
    end

    it 'requires a valid visibility' do
      expect(build(:packing_list_template, visibility: "secret")).not_to be_valid
    end

    it 'defaults to private visibility' do
      expect(described_class.new.visibility).to eq("private")
    end

    it 'requires a user' do
      expect(build(:packing_list_template, user: nil)).not_to be_valid
    end
  end

  describe 'associations' do
    it 'destroys items when destroyed' do
      template = create(:packing_list_template, :with_items, user: user)
      expect { template.destroy }.to change(PackingListTemplateItem, :count).by(-3)
    end

    it 'is destroyed with its user' do
      create(:packing_list_template, user: user)
      expect { user.destroy }.to change(described_class, :count).by(-1)
    end
  end

  describe '.visible_to_user' do
    let!(:own_private) { create(:packing_list_template, user: user) }
    let!(:own_public) { create(:packing_list_template, :public_template, user: user) }
    let!(:other_private) { create(:packing_list_template, user: other_user) }
    let!(:other_public) { create(:packing_list_template, :public_template, user: other_user) }

    it 'returns own templates and public templates of others' do
      expect(described_class.visible_to_user(user)).to contain_exactly(own_private, own_public, other_public)
    end
  end

  describe 'ownership and visibility helpers' do
    let(:template) { create(:packing_list_template, user: user) }

    it 'knows its owner' do
      expect(template.owned_by?(user)).to be true
      expect(template.owned_by?(other_user)).to be false
      expect(template.owned_by?(nil)).to be false
    end

    it 'is visible only to the owner while private' do
      expect(template.visible_to?(user)).to be true
      expect(template.visible_to?(other_user)).to be false
    end

    it 'is visible to everyone when public' do
      template.update!(visibility: "public")
      expect(template.visible_to?(other_user)).to be true
    end
  end

  describe '#total_items_count and #items_by_category' do
    it 'sums quantities and groups items' do
      template = create(:packing_list_template, :with_items, user: user)
      expect(template.total_items_count).to eq(4)
      expect(template.items_by_category.keys).to eq(%w[documents electronics entertainment])
    end
  end
end
