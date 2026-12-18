class PackingListTemplatesController < ApplicationController
  before_action :require_login
  before_action :set_template, only: [ :show, :edit, :update, :destroy ]
  before_action :ensure_owner_for_modifications, only: [ :edit, :update, :destroy ]

  def index
    templates = PackingListTemplate.visible_to_user(current_user)
                                   .includes(:user, :packing_list_template_items)
                                   .ordered
    own_templates, public_templates = templates.partition { |template| template.owned_by?(current_user) }

    render PackingListTemplates::IndexComponent.new(
      own_templates: own_templates,
      public_templates: public_templates,
      current_user: current_user
    )
  end

  def show
    render PackingListTemplates::ShowComponent.new(template: @template, current_user: current_user)
  end

  def new
    @template = current_user.packing_list_templates.build
    render PackingListTemplates::FormComponent.new(template: @template, current_user: current_user)
  end

  def create
    @template = current_user.packing_list_templates.build(template_params)

    if @template.save
      redirect_to @template, notice: "Template was successfully created."
    else
      render PackingListTemplates::FormComponent.new(template: @template, current_user: current_user), status: :unprocessable_entity
    end
  end

  def edit
    render PackingListTemplates::FormComponent.new(template: @template, current_user: current_user)
  end

  def update
    if @template.update(template_params)
      redirect_to @template, notice: "Template was successfully updated."
    else
      render PackingListTemplates::FormComponent.new(template: @template, current_user: current_user), status: :unprocessable_entity
    end
  end

  def destroy
    @template.destroy!
    redirect_to packing_list_templates_path, notice: "Template was successfully deleted."
  end

  private

  def set_template
    @template = PackingListTemplate.visible_to_user(current_user)
                                   .includes(:user, :packing_list_template_items)
                                   .find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to packing_list_templates_path, alert: "Template not found."
  end

  def ensure_owner_for_modifications
    unless @template.owned_by?(current_user)
      redirect_to packing_list_templates_path, alert: "You can only edit your own templates."
    end
  end

  def template_params
    params.require(:packing_list_template).permit(:name, :description, :visibility)
  end
end
