require "prawn"
require "prawn/table"

module Labs
  # US14: Generate a formatted PDF report for a lab result
  class PdfExportService
    def initialize(lab_result)
      @result = lab_result
      @order  = lab_result.lab_order
    end

    def generate
      Prawn::Document.new do |pdf|
        # Header
        pdf.text "MedLab Integration Portal", size: 20, style: :bold, align: :center
        pdf.text "Laboratory Result Report", size: 14, align: :center, color: "1a56a4"
        pdf.move_down 10
        pdf.stroke_horizontal_rule
        pdf.move_down 10

        # Patient Information
        pdf.text "Patient Information", size: 13, style: :bold
        pdf.table([
          [ "Patient Name", @order.patient_name ],
          [ "Date of Birth", format_date(@order.patient_dob) ],
          [ "MRN",          @order.patient_id.presence || "—" ],
          [ "Insurance ID", @order.patient_insurance_id.presence || "—" ]
        ], width: pdf.bounds.width, cell_style: { borders: [], padding: [ 2, 4 ] })

        pdf.move_down 10

        # Ordering Physician
        pdf.text "Ordering Physician", size: 13, style: :bold
        pdf.table([
          [ "Name",    @order.doctor.name ],
          [ "NPI",     @order.doctor.npi ],
          [ "Specialty", @order.doctor.specialty.presence || "—" ]
        ], width: pdf.bounds.width, cell_style: { borders: [], padding: [ 2, 4 ] })

        pdf.move_down 10

        # Laboratory
        pdf.text "Laboratory", size: 13, style: :bold
        pdf.table([
          [ "Name",     @order.laboratory.name ],
          [ "Protocol", @order.laboratory.order_format.upcase ]
        ], width: pdf.bounds.width, cell_style: { borders: [], padding: [ 2, 4 ] })

        pdf.move_down 10
        pdf.stroke_horizontal_rule
        pdf.move_down 10

        # Result Summary
        pdf.text "Result Summary", size: 13, style: :bold
        pdf.table([
          [ "Result Status",  @result.status.capitalize ],
          [ "Received At",    @result.received_at ? @result.received_at.strftime("%B %d, %Y %H:%M UTC") : "—" ],
          [ "Accession #",    @result.accession_number.presence || "—" ],
          [ "Abnormal Flag",  @result.abnormal_flag ? "YES – Review Required" : "No" ]
        ], width: pdf.bounds.width, cell_style: { borders: [], padding: [ 2, 4 ] })

        pdf.move_down 10

        # Observations table
        observations = Array(@result.result_data&.dig("observations") || [])
        if observations.any?
          pdf.text "Test Results", size: 13, style: :bold
          pdf.move_down 4

          rows = [ [ "Test Name", "LOINC", "Value", "Unit", "Ref Low", "Ref High", "Abnormal" ] ]
          observations.each do |obs|
            val   = obs["value"].to_s
            low   = obs["reference_range_low"].presence
            high  = obs["reference_range_high"].presence
            flag  = if low && val.to_f < low.to_f then "↓ Low"
                    elsif high && val.to_f > high.to_f then "↑ High"
                    else "Normal"
                    end
            rows << [
              obs["test_name"].to_s,
              obs["loinc_code"].to_s,
              val,
              obs["unit"].to_s,
              low || "—",
              high || "—",
              flag
            ]
          end

          pdf.table(rows,
            width: pdf.bounds.width,
            header: true,
            row_colors: [ "FFFFFF", "F0F4FF" ],
            cell_style: { size: 9, padding: [ 3, 4 ] }
          ) do |t|
            t.row(0).font_style = :bold
            t.row(0).background_color = "1a56a4"
            t.row(0).text_color = "FFFFFF"
          end
        else
          pdf.text "No structured observations available.", style: :italic
        end

        pdf.move_down 20
        pdf.stroke_horizontal_rule
        pdf.move_down 5
        pdf.text "Generated #{Time.current.strftime("%B %d, %Y %H:%M UTC")}",
                 size: 8, color: "888888", align: :right
      end.render
    end

    private

    def format_date(date)
      return "—" unless date
      date.respond_to?(:strftime) ? date.strftime("%B %d, %Y") : date.to_s
    end
  end
end
