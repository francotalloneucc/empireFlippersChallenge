require 'rails_helper'

RSpec.describe Listing, type: :model do
  describe 'database columns' do
    it 'has the expected database columns' do
      expect(Listing.column_names).to include(
        'listing_number',
        'listing_price',
        'status',
        'summary',
        'hubspot_deal_id',
        'created_at',
        'updated_at'
      )
    end

    it 'has correct column types' do
      columns = Listing.columns_hash
      expect(columns['listing_number'].type).to eq(:string)
      expect(columns['listing_price'].type).to eq(:decimal)
      expect(columns['status'].type).to eq(:string)
      expect(columns['summary'].type).to eq(:text)
      expect(columns['hubspot_deal_id'].type).to eq(:string)
      expect(columns['created_at'].type).to eq(:datetime)
      expect(columns['updated_at'].type).to eq(:datetime)
    end
  end

  describe 'creation' do
    it 'creates a valid listing with required attributes' do
      listing = Listing.create!(
        listing_number: '12345',
        listing_price: 50000.00,
        status: 'active',
        summary: 'Test listing summary'
      )

      expect(listing).to be_persisted
      expect(listing.listing_number).to eq('12345')
      expect(listing.listing_price).to eq(50000.00)
      expect(listing.status).to eq('active')
      expect(listing.summary).to eq('Test listing summary')
    end

    it 'persists timestamps automatically' do
      listing = Listing.create!(listing_number: '12345')

      expect(listing.created_at).to be_present
      expect(listing.updated_at).to be_present
    end
  end

  describe '#hubspot_deal_id' do
    it 'allows nil hubspot_deal_id for new listings' do
      listing = Listing.new(
        listing_number: '12345',
        listing_price: 50000.00,
        hubspot_deal_id: nil
      )

      expect(listing.hubspot_deal_id).to be_nil
    end

    it 'stores hubspot_deal_id when synced' do
      listing = Listing.create!(
        listing_number: '12345',
        listing_price: 50000.00,
        hubspot_deal_id: 'hs-deal-123'
      )

      expect(listing.hubspot_deal_id).to eq('hs-deal-123')
    end

    it 'updates hubspot_deal_id after creation' do
      listing = Listing.create!(listing_number: '12345')
      expect(listing.hubspot_deal_id).to be_nil

      listing.update!(hubspot_deal_id: 'new-deal-456')
      expect(listing.reload.hubspot_deal_id).to eq('new-deal-456')
    end
  end
end
