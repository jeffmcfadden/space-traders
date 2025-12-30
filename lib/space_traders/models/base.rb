module SpaceTraders
  module Models
    # Shared model behavior module
    # Include this in all model classes instead of inheriting from Base
    module BaseMethods
      def self.included(base)
        base.plugin :timestamps, update_on_create: true
        base.plugin :validation_helpers
        base.plugin :json_serializer
      end
    end
  end
end
