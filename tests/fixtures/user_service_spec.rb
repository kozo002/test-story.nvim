# frozen_string_literal: true

require "rails_helper"

RSpec.describe UserService do
  subject(:service) { described_class.new(params) }

  let(:params) { { name: "Alice", email: "alice@example.com" } }

  describe "#create" do
    context "with valid attributes" do
      it "creates a user" do
        expect { service.create }.to change(User, :count).by(1)
      end

      it "sends a confirmation email" do
        expect { service.create }.to change(ActionMailer::Base.deliveries, :count).by(1)
      end
    end

    context "with invalid attributes" do
      let(:params) { { name: "" } }

      it { is_expected.not_to be_valid }

      xit "is not implemented yet" do
        expect(service.create).to be_nil
      end
    end
  end

  describe "#destroy" do
    specify "removes the user" do
      expect { service.destroy }.to change(User, :count).by(-1)
    end
  end
end
