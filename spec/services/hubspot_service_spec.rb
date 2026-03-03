require 'rails_helper'

RSpec.describe HubspotService do
  let(:listing) do
    Listing.create!(
      listing_number: '12345',
      listing_price: 50000.00,
      status: 'active',
      summary: 'A great ecommerce business'
    )
  end

  let(:hubspot_client) { double('Hubspot::Client') }
  let(:crm) { double('CRM') }
  let(:deals) { double('Deals') }
  let(:basic_api) { double('BasicApi') }

  before do
    allow(Hubspot::Client).to receive(:new).and_return(hubspot_client)
    allow(hubspot_client).to receive(:crm).and_return(crm)
    allow(crm).to receive(:deals).and_return(deals)
    allow(deals).to receive(:basic_api).and_return(basic_api)
  end

  describe '#initialize' do
    it 'sets the listing and creates a Hubspot client with access token' do
      expect(Hubspot::Client).to receive(:new).with(access_token: ENV["HUBSPOT_ACCESS_TOKEN"])

      service = HubspotService.new(listing)
      expect(service.instance_variable_get(:@listing)).to eq(listing)
    end
  end

  describe '#sync_deal' do
    context 'when listing does not have a hubspot_deal_id' do
      it 'creates a new deal in Hubspot' do
        response = double(id: 'new-deal-id-123')

        expect(basic_api).to receive(:create).with(
          simple_public_object_input_for_create: {
            properties: {
              dealname: "Listing 12345",
              amount: 50000.00,
              closedate: kind_of(String),
              description: 'A great ecommerce business'
            }
          }
        ).and_return(response)

        service = HubspotService.new(listing)
        service.sync_deal

        expect(listing.reload.hubspot_deal_id).to eq('new-deal-id-123')
      end
    end

    context 'when listing already has a hubspot_deal_id' do
      before do
        listing.update!(hubspot_deal_id: 'existing-deal-456')
      end

      it 'updates the existing deal in Hubspot' do
        expect(basic_api).to receive(:update).with(
          deal_id: 'existing-deal-456',
          simple_public_object_input: {
            properties: {
              dealname: "Listing 12345",
              amount: 50000.00,
              closedate: kind_of(String),
              description: 'A great ecommerce business'
            }
          }
        )

        service = HubspotService.new(listing)
        service.sync_deal
      end

      it 'does not change the hubspot_deal_id' do
        allow(basic_api).to receive(:update)

        service = HubspotService.new(listing)
        expect { service.sync_deal }.not_to change { listing.reload.hubspot_deal_id }
      end
    end
  end

  describe '#deal_properties (private method)' do
    it 'returns correct properties hash with listing data' do
      service = HubspotService.new(listing)
      properties = service.send(:deal_properties)

      expect(properties[:dealname]).to eq("Listing 12345")
      expect(properties[:amount]).to eq(50000.00)
      expect(properties[:description]).to eq('A great ecommerce business')
      expect(properties[:closedate]).to be_a(String)
    end

    it 'sets closedate to 30 days from now in ISO8601 format' do
      service = HubspotService.new(listing)
      properties = service.send(:deal_properties)

      expected_date = 30.days.from_now.iso8601
      expect(properties[:closedate]).to eq(expected_date)
    end
  end
end
