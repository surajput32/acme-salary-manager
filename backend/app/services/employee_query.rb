class EmployeeQuery
  SORT_COLUMNS = {
    "full_name" => Employee.arel_table[:full_name],
    "country" => Employee.arel_table[:country],
    "department" => Employee.arel_table[:department],
    "level" => Employee.arel_table[:level],
    "salary_usd" => Employee.arel_table[:salary_usd],
    "hired_on" => Employee.arel_table[:hired_on]
  }.freeze

  def initialize(params)
    @params = params
  end

  def relation
    scope = Employee.all
    scope = apply_search(scope)
    apply_filters(scope)
  end

  def sorted_relation
    column, direction = parse_sort
    relation.order(direction == :desc ? column.desc : column.asc)
  end

  private

  def apply_search(scope)
    query = @params[:q].to_s.strip
    return scope if query.blank?

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"
    scope.where("employees.full_name ILIKE :pattern OR employees.email ILIKE :pattern OR employees.employee_code ILIKE :pattern",
                pattern:)
  end

  def apply_filters(scope)
    [ :country, :department, :level, :currency ].each do |field|
      value = @params[field].to_s.strip
      scope = scope.where("employees.#{field} = ?", value) if value.present?
    end

    min_salary = parse_decimal(@params[:min_salary_usd])
    max_salary = parse_decimal(@params[:max_salary_usd])
    scope = scope.where("employees.salary_usd >= ?", min_salary) if min_salary
    scope = scope.where("employees.salary_usd <= ?", max_salary) if max_salary
    scope
  end

  def parse_decimal(value)
    BigDecimal(value.to_s)
  rescue ArgumentError
    nil
  end

  def parse_sort
    sort = @params[:sort].to_s.strip
    column_name, direction = sort.split(/\s+/, 2)
    column = SORT_COLUMNS[column_name]
    return [ SORT_COLUMNS["full_name"], :asc ] unless column

    direction = direction&.downcase == "desc" ? :desc : :asc
    [ column, direction ]
  end
end
