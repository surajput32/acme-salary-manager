module Api
  module V1
    class EmployeesController < ApplicationController
      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable
      rescue_from ActionController::ParameterMissing, with: :unprocessable

      def index
        page = positive_integer(params[:page], 1)
        per_page = positive_integer(params[:per_page], 25).clamp(1, 100)
        query = EmployeeQuery.new(params)
        scope = query.sorted_relation
        total_count = scope.count
        total_pages = (total_count.to_f / per_page).ceil
        data = scope.offset((page - 1) * per_page).limit(per_page)

        render json: {
          data: data.as_json,
          meta: {
            page:,
            per_page:,
            total_count:,
            total_pages:
          }
        }
      end

      def show
        employee = Employee.find(params[:id])
        revisions = employee.salary_revisions.order(created_at: :desc, id: :desc)
        render json: employee.as_json.merge(salary_revisions: revisions.as_json)
      end

      def salary
        employee = Employee.find(params[:id])
        reason = (params.dig(:employee, :reason) || params[:reason]).to_s.strip
        if reason.blank?
          return render json: { errors: [ "Reason can't be blank" ] }, status: :unprocessable_entity
        end

        employee.transaction do
          employee.lock!
          old_salary = employee.annual_base_salary
          old_salary_usd = employee.salary_usd
          employee.update!(annual_base_salary: salary_params[:annual_base_salary])
          employee.salary_revisions.create!(
            old_salary:,
            new_salary: employee.annual_base_salary,
            old_salary_usd:,
            new_salary_usd: employee.salary_usd,
            currency: employee.currency,
            reason:
          )
        end

        render json: employee.reload.as_json
      end

      private

      def salary_params
        if params[:employee].present?
          params.require(:employee).permit(:annual_base_salary)
        else
          params.permit(:annual_base_salary)
        end
      end

      def positive_integer(value, default)
        Integer(value)
      rescue ArgumentError, TypeError
        default
      else
        Integer(value).positive? ? Integer(value) : default
      end

      def not_found
        render json: { error: "Employee not found" }, status: :not_found
      end

      def unprocessable(exception)
        errors = exception.respond_to?(:record) && exception.record ?
          exception.record.errors.full_messages : [ exception.message ]
        render json: { errors: }, status: :unprocessable_entity
      end
    end
  end
end
