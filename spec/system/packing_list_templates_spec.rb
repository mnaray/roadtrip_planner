require 'rails_helper'

RSpec.describe "Packing list templates", type: :system do
  let(:user) { create(:user) }
  let(:road_trip) { create(:road_trip, user: user) }

  def login_as(user)
    visit login_path
    fill_in 'Username', with: user.username
    fill_in 'Password', with: 'password123'
    click_button 'Sign In'
  end

  before { login_as(user) }

  it 'creates a template and adds items to it' do
    visit root_path
    click_link 'Packing Templates'
    click_link 'New Template'
    fill_in 'Template Name', with: 'Weekend Essentials'
    click_button 'Create Template'

    expect(page).to have_content('Template was successfully created.')

    click_link 'Add Item'
    fill_in 'Item Name', with: 'Toothbrush'
    fill_in 'Quantity', with: '2'
    select 'Hygiene', from: 'Category'
    click_button 'Add Item'

    expect(page).to have_content('Toothbrush')
    expect(page).to have_content('×2')
  end

  it 'creates a packing list from a template' do
    template = create(:packing_list_template, :with_items, name: "Roadtrip Basics", user: user)

    visit new_road_trip_packing_list_path(road_trip)
    fill_in 'Packing List Name', with: 'My Trip List'
    select template.name, from: 'Start from Template (optional)'
    click_button 'Create Packing List'

    expect(page).to have_content('Packing list was successfully created.')
    expect(page).to have_content('Passport')
    expect(page).to have_content('Phone charger')
    expect(page).to have_content('Board game')
  end

  it 'saves an existing packing list as a template' do
    list = create(:packing_list, name: "Ski Trip", road_trip: road_trip, user: user)
    create(:packing_list_item, packing_list: list, name: "Ski goggles", category: "clothes", packed: true)

    visit road_trip_packing_list_path(road_trip, list)
    click_button 'Save as Template'

    expect(page).to have_content('Packing list was saved as template "Ski Trip".')
    expect(page).to have_content('Ski goggles')
    expect(page).to have_current_path(packing_list_template_path(PackingListTemplate.last))
  end

  it 'applies a template to an existing packing list' do
    template = create(:packing_list_template, :with_items, name: "Extras", user: user)
    list = create(:packing_list, road_trip: road_trip, user: user)

    visit road_trip_packing_list_path(road_trip, list)
    select template.name, from: 'Add items from template'
    click_button 'Apply Template'

    expect(page).to have_content('Added 3 items from template "Extras".')
    expect(page).to have_content('Passport')
  end
end
