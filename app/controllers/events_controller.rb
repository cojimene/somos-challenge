class EventsController < ApplicationController
  def create
    installation = EventCreateService.call(create_params)

    if installation.technician_id
      render json: {
        message: 'Installation assigned successfully',
        technician_id: installation.technician_id,
        installation_id: installation.installation_id
      }
    else
      render json: {
        message: 'Installation not assigned',
        error: 'Technicians are not available to assign the installation'
      }
    end
  end

  private

  def create_params
    params.require(:event).permit(:installation_id, :start_time, :end_time)
  end
end
