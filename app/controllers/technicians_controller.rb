class TechniciansController < ApplicationController
  def schedule
    technician = Technician.find(params[:id])

    render json: {
      events: technician.events.as_json(only: %i[type installation_id start_time end_time])
    }
  end

  def schedules
    technicians = Technician.where(id: params[:ids]).includes(:events)

    render json: technicians,
      only: %i[name id],
      include: {events: {only: %i[type installation_id start_time end_time]}}
  end
end
