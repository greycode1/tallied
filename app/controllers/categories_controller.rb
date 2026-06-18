class CategoriesController < ApplicationController
  before_action :set_category, only: [ :edit, :update ]

  def index
    @categories = policy_scope(Category).ordered
    authorize Category
  end

  def new
    @category = current_organization.categories.build
    authorize @category
  end

  def create
    @category = current_organization.categories.build(category_params)
    authorize @category

    if @category.save
      redirect_to categories_path, notice: "Category created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @category.update(category_params)
      redirect_to categories_path, notice: "Category updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_category
    @category = policy_scope(Category).find(params[:id])
    authorize @category
  end

  def category_params
    params.require(:category).permit(:name, :category_type)
  end
end
