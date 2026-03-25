# Seed laboratories
quest = Laboratory.find_or_create_by!(name: "Quest Diagnostics") do |lab|
  lab.adapter_type  = "rest"
  lab.endpoint_url  = "https://api.questdiagnostics.com/v1"   # illustrative
  lab.order_format  = "json"
  lab.result_format = "json"
  lab.active        = true
end

labcorp = Laboratory.find_or_create_by!(name: "LabCorp") do |lab|
  lab.adapter_type  = "rest"
  lab.endpoint_url  = "https://api.labcorp.com/v1"            # illustrative
  lab.order_format  = "json"
  lab.result_format = "json"
  lab.active        = true
end

regional = Laboratory.find_or_create_by!(name: "Regional Hospital Lab") do |lab|
  lab.adapter_type  = "file"
  lab.endpoint_url  = nil
  lab.order_format  = "hl7"
  lab.result_format = "hl7"
  lab.active        = true
end

# Seed lab tests
[
  { laboratory: quest,    name: "Complete Blood Count (CBC)",      loinc_code: "58410-2",  cpt_code: "85025", price: 25.00 },
  { laboratory: quest,    name: "Comprehensive Metabolic Panel",   loinc_code: "24323-8",  cpt_code: "80053", price: 35.00 },
  { laboratory: quest,    name: "Lipid Panel",                     loinc_code: "57698-3",  cpt_code: "80061", price: 30.00 },
  { laboratory: quest,    name: "Hemoglobin A1C",                  loinc_code: "59261-8",  cpt_code: "83036", price: 28.00 },
  { laboratory: labcorp,  name: "Complete Blood Count (CBC)",      loinc_code: "58410-2",  cpt_code: "85025", price: 22.00 },
  { laboratory: labcorp,  name: "Thyroid Stimulating Hormone",     loinc_code: "11580-8",  cpt_code: "84443", price: 40.00 },
  { laboratory: labcorp,  name: "Basic Metabolic Panel",           loinc_code: "51990-0",  cpt_code: "80048", price: 20.00 },
  { laboratory: regional, name: "Urinalysis",                      loinc_code: "24357-6",  cpt_code: "81001", price: 15.00 },
  { laboratory: regional, name: "Complete Blood Count (CBC)",      loinc_code: "58410-2",  cpt_code: "85025", price: 20.00 },
].each do |attrs|
  lab = attrs.delete(:laboratory)
  lab.lab_tests.find_or_create_by!(name: attrs[:name]) do |t|
    t.loinc_code = attrs[:loinc_code]
    t.cpt_code   = attrs[:cpt_code]
    t.price      = attrs[:price]
  end
end

# Seed a doctor
doctor = Doctor.find_or_create_by!(npi: "1234567890") do |d|
  d.name      = "Dr. Jane Smith"
  d.email     = "jane.smith@example.com"
  d.specialty = "Internal Medicine"
  d.password  = "password123"
end

puts "Seeded: #{Laboratory.count} labs, #{LabTest.count} tests, #{Doctor.count} doctors"
