class HubspotService
    def initialize(listing)
        @listing = listing
        @client = Hubspot::Client.new(access_token: ENV["HUBSPOT_ACCESS_TOKEN"])
    end

    def sync_deal
        if @listing.hubspot_deal_id.present?
            update_deal
        else
            create_deal
        end
    end


    private

    def create_deal
        response = @client.crm.deals.basic_api.create(
            simple_public_object_input_for_create: {
                properties: deal_properties
            }
        )
        @listing.update(hubspot_deal_id: response.id)
    end

    def update_deal
        @client.crm.deals.basic_api.update(
            deal_id: @listing.hubspot_deal_id,
            simple_public_object_input: {
                properties: deal_properties
            }
        )
    end

    def deal_properties
        {
            dealname: "Listing #{@listing.listing_number}",
            amount: @listing.listing_price,
            closedate: 30.days.from_now.iso8601,
            description: @listing.summary
        }
    end
end
