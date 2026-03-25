module Labs
  class AdapterFactory
    ADAPTERS = {
      "rest" => Labs::RestAdapter,
      "file" => Labs::FileAdapter
    }.freeze

    def self.for(laboratory)
      adapter_class = ADAPTERS[laboratory.adapter_type]
      raise ArgumentError, "Unknown adapter type: #{laboratory.adapter_type}" unless adapter_class
      adapter_class.new(laboratory)
    end
  end
end
