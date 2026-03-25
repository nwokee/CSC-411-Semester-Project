module Labs
  class BaseAdapter
    attr_reader :laboratory

    def initialize(laboratory)
      @laboratory = laboratory
    end

    # Transmit a LabOrder to the lab.
    # Returns a Hash: { success: bool, external_order_id: str, message: str }
    def transmit_order(_lab_order)
      raise NotImplementedError, "#{self.class}#transmit_order not implemented"
    end

    # Fetch results for a LabOrder from the lab (polling).
    # Returns a Hash: { success: bool, result_data: Hash, raw_payload: str, raw_format: str }
    def fetch_result(_lab_order)
      raise NotImplementedError, "#{self.class}#fetch_result not implemented"
    end

    private

    # Build a normalized order payload (JSON) from a LabOrder.
    def build_order_payload(lab_order)
      {
        order_id:       lab_order.id,
        priority:       lab_order.priority,
        clinical_notes: lab_order.clinical_notes,
        patient: {
          name:         lab_order.patient_name,
          dob:          lab_order.patient_dob,
          id:           lab_order.patient_id,
          insurance_id: lab_order.patient_insurance_id
        },
        ordering_provider: {
          name:      lab_order.doctor.name,
          npi:       lab_order.doctor.npi,
          specialty: lab_order.doctor.specialty
        },
        tests: lab_order.lab_tests.map { |t|
          { name: t.name, loinc_code: t.loinc_code, cpt_code: t.cpt_code }
        }
      }
    end
  end
end
