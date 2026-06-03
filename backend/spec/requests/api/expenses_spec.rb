require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
    let!(:older_expense) do
      Expense.create!(
        description: "Older expense",
        amount: 100.00,
        category: food_category,
        date: 2.days.ago.to_date,
        created_at: Time.current,
        updated_at: Time.current
      )
    end

    let!(:newer_expense) do
      Expense.create!(
        description: "Newer expense",
        amount: 50.00,
        category: transport_category,
        date: Date.current,
        created_at: 1.day.ago,
        updated_at: 1.day.ago
      )
    end

    it "returns all expenses with category information" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end

    it "returns expenses in descending order by expense date" do
      get "/api/expenses"

      json = JSON.parse(response.body)
      expect(json.first["id"]).to eq(newer_expense.id)
      expect(json.last["id"]).to eq(older_expense.id)
    end

    it "returns expenses in descending order by creation time when expense dates match" do
      matching_date = Date.current
      earlier_created = Expense.create!(
        description: "Earlier created",
        amount: 75.00,
        category: food_category,
        date: matching_date,
        created_at: 2.hours.ago,
        updated_at: 2.hours.ago
      )
      later_created = Expense.create!(
        description: "Later created",
        amount: 125.00,
        category: transport_category,
        date: matching_date,
        created_at: 1.hour.ago,
        updated_at: 1.hour.ago
      )

      get "/api/expenses"

      json = JSON.parse(response.body)
      matching_date_ids = json
                          .select { |expense| expense["date"] == matching_date.to_s }
                          .map { |expense| expense["id"] }

      expect(matching_date_ids).to eq([
        later_created.id,
        earlier_created.id,
        newer_expense.id
      ])
    end

    it "filters expenses by expense date when year and month are provided" do
      Expense.create!(
        description: "Created this month but spent last month",
        amount: 25.00,
        category: food_category,
        date: 1.month.ago.to_date,
        created_at: Time.current,
        updated_at: Time.current
      )

      get "/api/expenses", params: { year: Date.current.year, month: Date.current.month }

      json = JSON.parse(response.body)
      expect(json.map { |expense| expense["id"] }).to include(newer_expense.id)
      expect(json.map { |expense| expense["date"] }).to all(start_with(Date.current.strftime("%Y-%m")))
    end
  end

  describe "POST /api/expenses" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          expense: {
            description: "Team Lunch",
            amount: 150.50,
            category_id: food_category.id,
            date: Date.today
          }
        }
      end

      it "creates a new expense" do
        expect {
          post "/api/expenses", params: valid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["description"]).to eq("Team Lunch")
        expect(json["amount"]).to eq(150.5)
      end
    end

    context "with invalid parameters" do
      it "with negative amounts" do
        invalid_params = {
          expense: {
            description: "Invalid expense",
            amount: -100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "with empty descriptions" do
        invalid_params = {
          expense: {
            description: "",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end
  end
end
