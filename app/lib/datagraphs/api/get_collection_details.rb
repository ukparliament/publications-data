module Datagraphs
  module Api
    class GetCollectionDetails < Base
      def for(collection_id: 'urn:publications-data:Collection:67I7X2pZRc65c0cfNz0pBp')
        @collection_id = collection_id.split(':').last

        # Call is a method in base
        response = call

        json_response = JSON.parse(response.body)
        json_response.deep_transform_keys!(&:underscore)

        Hashie::Mash.new(json_response)
      end

      def url
        "#{base_url}#{project_id}/Collection/#{@collection_id}?embed=hasLeadMember.id"
      end
    end
  end
end
