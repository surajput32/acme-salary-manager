module Api
  module V1
    class AnalyticsController < ApplicationController
      BREAKDOWN_COLUMNS = {
        "country" => Employee.arel_table[:country],
        "department" => Employee.arel_table[:department],
        "level" => Employee.arel_table[:level]
      }.freeze

      def summary
        relation = EmployeeQuery.new(params).relation
        render json: {
          data: {
            total_headcount: relation.count,
            total_payroll_usd: aggregate(relation, "SUM(employees.salary_usd)"),
            avg_salary_usd: aggregate(relation, "AVG(employees.salary_usd)"),
            min_salary_usd: aggregate(relation, "MIN(employees.salary_usd)"),
            max_salary_usd: aggregate(relation, "MAX(employees.salary_usd)"),
            median_salary_usd: aggregate(relation, "PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY employees.salary_usd)")
          },
          breakdowns: {
            country: breakdown(relation, "country"),
            department: breakdown(relation, "department"),
            level: breakdown(relation, "level")
          }
        }
      end

      private

      def aggregate(relation, expression)
        relation.pick(Arel.sql(expression))
      end

      def breakdown(relation, key)
        column = BREAKDOWN_COLUMNS.fetch(key)
        relation
          .group(column)
          .select(
            column.as("group_value"),
            "COUNT(*) AS headcount",
            "SUM(employees.salary_usd) AS payroll_usd",
            "AVG(employees.salary_usd) AS avg_salary_usd",
            "MIN(employees.salary_usd) AS min_salary_usd",
            "MAX(employees.salary_usd) AS max_salary_usd",
            "PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY employees.salary_usd) AS median_salary_usd"
          )
          .order(column.asc)
          .map do |row|
            {
              key => row.group_value,
              headcount: row.headcount.to_i,
              payroll_usd: row.payroll_usd,
              avg_salary_usd: row.avg_salary_usd,
              min_salary_usd: row.min_salary_usd,
              max_salary_usd: row.max_salary_usd,
              median_salary_usd: row.median_salary_usd
            }
          end
      end
    end
  end
end
