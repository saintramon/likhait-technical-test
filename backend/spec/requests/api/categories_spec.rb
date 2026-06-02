require 'rails_helper'

RSpec.describe "Api::Categories", type: :request do
  describe "GET /api/categories" do
    let!(:food) { Category.find_or_create_by!(name: "Food") }
    let!(:transport) { Category.find_or_create_by!(name: "Transport") }
    let!(:supplies) { Category.find_or_create_by!(name: "Supplies") }

    it "returns all categories" do
      get "/api/categories"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.map { |c| c["name"] }).to include("Food", "Transport", "Supplies")
    end

    it "returns categories in alphabetical order" do
      get "/api/categories"

      json = JSON.parse(response.body)
      names = json.map { |c| c["name"] }
      expect(names).to eq(names.sort)
    end
  end

  describe "POST /api/categories" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          category: {
            name: "New Category"
          }
        }
      end

      it "creates a new category" do
        expect {
          post "/api/categories", params: valid_params, as: :json
        }.to change(Category, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)

        expect(json["name"]).to eq("New Category")
      end
    end

    context "with invalid parameters" do
      let!(:category1) { Category.find_or_create_by!(name: "Food") }

      it "with blank category name" do
        invalid_params = {
          category: {
            name: ""
          }
        }

        expect {
          post "/api/categories", params: invalid_params, as: :json
        }.not_to change(Category, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "with duplicate category name" do
        invalid_params = {
          category: {
            name: "Food"
          }
        }

        expect {
          post "/api/categories", params: invalid_params, as: :json
        }.not_to change(Category, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
