class EmpireFlippersClient
    BASE_URL = "https://api.empireflippers.com/api/v1/listings/list"

    def fetch_listings
        listings = []
        page = 1


        loop do
            response = HTTParty.get(BASE_URL, query:{
            page: page,
            limit:100,
            listing_status: "For Sale"
            })

        
            data = response.parsed_response["data"]["listings"]
            break if data.empty?

            listings.concat(data)
            page += 1
        end

        listings
    end
end