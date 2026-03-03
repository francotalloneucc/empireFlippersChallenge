class SyncListingsJob
    include Sidekiq::Job

    def perform
        client = EmpireFlippersClient.new
        listings = client.fetch_listings

        listings.each do |listing_data|
            listing = Listing.find_or_create_by(
                listing_number: listing_data["listing_number"]
            )

            listing.update(
                listing_price: listing_data["listing_price"],
                status: listing_data["listing_status"],
                summary: listing_data["summary"]
            )

            HubspotService.new(listing).sync_deal
        end
    end
end
