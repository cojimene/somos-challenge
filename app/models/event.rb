class Event < ApplicationRecord
  self.real_inheritance_column = nil

  belongs_to :technician, optional: true

  enum :type, {installation: 0, travel: 1}

  validates_presence_of :start_time, :end_time, :type
end
