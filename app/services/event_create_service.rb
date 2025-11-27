class EventCreateService
  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @installation_id = params[:installation_id]
    @start_time = params[:start_time].to_time
    @end_time = params[:end_time].to_time
  end


  def call
    @technician_id = find_technician
    @installation = create_installation
    @travel = create_travel if @technician_id

    @installation
  end

  private

  def create_installation
    Event.create(
      installation_id: @installation_id,
      start_time: @start_time,
      end_time: @end_time,
      type: :installation,
      technician_id: @technician_id
    )
  end

  def create_travel
    Event.create(
      installation_id: nil,
      start_time: @end_time,
      end_time: @end_time + 1.hour,
      type: :travel,
      technician_id: @technician_id
    )
  end

  def find_technician
    return nil if @start_time.hour < 8 || @end_time > (@end_time.at_beginning_of_day + 18.hours)
    byebug
    if free_in_day_technicians.present?
      free_in_day_technicians.sample
    else
      less_busy_technician_in_day
    end
  end

  def not_available_technicians
    @not_available_technicians ||=
      Event.where(
        '(start_time >= :start_time AND start_time < :end_time) OR (end_time > :start_time AND end_time <= :end_time)',
        start_time: @start_time,
        end_time: @end_time + 1.hour # plus 1 hour because we need to add the travel
      ).distinct.pluck(:technician_id) << nil # Adding nil because he has a lot of unasigned installations
  end

  def free_in_day_technicians
    @free_in_day_technicians ||=
      begin
        busy_technicians =
          Event.where(
            start_time: (@start_time.at_beginning_of_day..@start_time.at_end_of_day)
          ).select(:technician_id)

        Technician.where.not(id: busy_technicians).ids
      end
  end

  def less_busy_technician_in_day
    # looks for the less bussy technician in the day and not overlaping with the new installation

    @less_busy_technician_in_day ||=
      Event
        .select('SUM(end_time - start_time) AS hours', :technician_id)
        .group(:technician_id)
        .where(start_time: (@start_time.at_beginning_of_day..@start_time.at_end_of_day))
        .where.not(technician_id: not_available_technicians)
        .order(hours: :asc)
        .first&.technician_id
  end
end
