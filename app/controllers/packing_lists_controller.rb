class PackingListsController < ApplicationController
  before_action :require_login
  before_action :set_road_trip
  before_action :set_packing_list, only: [ :show, :edit, :update, :destroy, :save_as_template, :apply_template ]
  before_action :ensure_owner_for_modifications, only: [ :edit, :update, :destroy, :apply_template ]

  def index
    @packing_lists = @road_trip.packing_lists.includes(:packing_list_items).visible_to_user(current_user)
    render PackingLists::IndexComponent.new(road_trip: @road_trip, packing_lists: @packing_lists, current_user: current_user)
  end

  def show
    @packing_list_items = @packing_list.packing_list_items.includes(:packing_list)
    render PackingLists::ShowComponent.new(road_trip: @road_trip, packing_list: @packing_list, packing_list_items: @packing_list_items,
                                           current_user: current_user, templates: available_templates)
  end

  def new
    @packing_list = @road_trip.packing_lists.build
    render_new_form
  end

  def create
    @packing_list = @road_trip.packing_lists.build(packing_list_params)
    @packing_list.user = current_user
    template = find_template if params[:template_id].present?

    if params[:template_id].present? && template.nil?
      @packing_list.errors.add(:base, "Selected template was not found.")
      render_new_form(status: :unprocessable_entity)
    elsif !@packing_list.valid?
      render_new_form(status: :unprocessable_entity)
    else
      template ? PackingLists::FromTemplate.call(packing_list: @packing_list, template: template) : @packing_list.save!
      redirect_to [ @road_trip, @packing_list ], notice: "Packing list was successfully created."
    end
  end

  def edit
    render PackingLists::EditComponent.new(road_trip: @road_trip, packing_list: @packing_list, current_user: current_user)
  end

  def update
    if @packing_list.update(packing_list_params)
      redirect_to [ @road_trip, @packing_list ], notice: "Packing list was successfully updated."
    else
      render PackingLists::EditComponent.new(road_trip: @road_trip, packing_list: @packing_list, current_user: current_user), status: :unprocessable_entity
    end
  end

  def destroy
    @packing_list.destroy!
    redirect_to [ @road_trip, :packing_lists ], notice: "Packing list was successfully deleted."
  end

  def save_as_template
    template = PackingListTemplates::FromList.call(packing_list: @packing_list, user: current_user)
    redirect_to template, notice: "Packing list was saved as template \"#{template.name}\"."
  end

  def apply_template
    template = find_template

    if template
      added = PackingLists::FromTemplate.call(packing_list: @packing_list, template: template, skip_duplicates: true)
      redirect_to [ @road_trip, @packing_list ], notice: "Added #{added} #{"item".pluralize(added)} from template \"#{template.name}\"."
    else
      redirect_to [ @road_trip, @packing_list ], alert: "Template not found."
    end
  end

  private

  def available_templates
    PackingListTemplate.visible_to_user(current_user).ordered
  end

  def find_template
    available_templates.find_by(id: params[:template_id])
  end

  def render_new_form(status: :ok)
    render PackingLists::NewComponent.new(road_trip: @road_trip, packing_list: @packing_list, current_user: current_user,
                                          templates: available_templates, selected_template_id: params[:template_id]),
           status: status
  end

  def set_road_trip
    @road_trip = RoadTrip.find(params[:road_trip_id])

    # Check if user has access (is owner or participant)
    unless @road_trip.can_access?(current_user)
      redirect_to road_trips_path, alert: "You don't have access to this road trip."
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to road_trips_path, alert: "Road trip not found."
  end

  def set_packing_list
    @packing_list = @road_trip.packing_lists.visible_to_user(current_user).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to [ @road_trip, :packing_lists ], alert: "Packing list not found."
  end

  def ensure_owner_for_modifications
    unless @packing_list.owned_by?(current_user)
      redirect_to [ @road_trip, :packing_lists ], alert: "You can only edit your own packing lists."
    end
  end

  def packing_list_params
    params.require(:packing_list).permit(:name, :visibility)
  end
end
