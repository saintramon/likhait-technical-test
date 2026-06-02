require 'rails_helper'

RSpec.describe Expense, type: :model do
  let(:category) { Category.create!(name: "Test Category") }

  it "is valid with today's date" do
    expense = Expense.new(
      description: "Lunch",
      amount: 100,
      category: category,
      date: Date.current
    )

    expect(expense).to be_valid
  end

  it "is valid with a past date" do
    expense = Expense.new(
      description: "Taxi",
      amount: 50,
      category: category,
      date: Date.current.yesterday
    )

    expect(expense).to be_valid
  end

  it "is invalid with a future date" do
    expense = Expense.new(
      description: "Future expense",
      amount: 100,
      category: category,
      date: Date.current.tomorrow
    )

    expect(expense).not_to be_valid
    expect(expense.errors[:date]).to include("Entered date is in the future")
  end
end
