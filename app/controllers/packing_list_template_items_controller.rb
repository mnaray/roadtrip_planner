class PackingListTemplateItemsController < ApplicationController
  before_action :require_login
  before_action :set_template
  before_action :set_item, only: [ :edit, :update, :destroy ]

  def new
    @item = @template.packing_list_template_items.build
    render_form
  end

  def create
    @item = @template.packing_list_template_items.build(item_params)

    if @item.save
      redirect_to @template, notice: "Item was successfully added to template."
    else
      render_form(status: :unprocessable_entity)
    end
  end

  def edit
    render_form
  end

  def update
    if @item.update(item_params)
      redirect_to @template, notice: "Item was successfully updated."
    else
      render_form(status: :unprocessable_entity)
    end
  end

  def destroy
    @item.destroy!
    redirect_to @template, notice: "Item was successfully removed from template."
  end

  private

  # Only the owner may modify a template's items
  def set_template
    @template = current_user.packing_list_templates.find(params[:packing_list_template_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to packing_list_templates_path, alert: "Template not found or you can only edit your own templates."
  end

  def set_item
    @item = @template.packing_list_template_items.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to @template, alert: "Template item not found."
  end

  def render_form(status: :ok)
    render PackingListTemplateItems::FormComponent.new(template: @template, item: @item, current_user: current_user), status: status
  end

  def item_params
    params.require(:packing_list_template_item).permit(:name, :quantity, :category, :optional)
  end
end
