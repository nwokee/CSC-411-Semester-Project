class UnmatchedResult < ApplicationRecord
  validates :reason, presence: true
end
