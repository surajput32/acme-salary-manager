class CreateSalaryManagement < ActiveRecord::Migration[8.1]
  def change
    create_table :fx_rates do |t|
      t.string :currency, null: false
      t.decimal :rate_to_usd, precision: 12, scale: 6, null: false

      t.timestamps
    end
    add_index :fx_rates, :currency, unique: true

    create_table :employees do |t|
      t.string :employee_code, null: false
      t.string :full_name, null: false
      t.string :email, null: false
      t.string :country, null: false
      t.string :department, null: false
      t.string :job_title, null: false
      t.string :level, null: false
      t.string :currency, null: false
      t.decimal :annual_base_salary, precision: 14, scale: 2, null: false
      t.decimal :salary_usd, precision: 14, scale: 2, null: false
      t.date :hired_on, null: false

      t.timestamps
    end
    add_index :employees, :employee_code, unique: true
    add_index :employees, :email, unique: true
    add_index :employees, :department
    add_index :employees, :level
    add_index :employees, :currency
    add_index :employees, :salary_usd
    add_index :employees, [:country, :department]
    add_foreign_key :employees, :fx_rates, column: :currency, primary_key: :currency

    create_table :salary_revisions do |t|
      t.references :employee, null: false, foreign_key: true
      t.decimal :old_salary, precision: 14, scale: 2
      t.decimal :new_salary, precision: 14, scale: 2
      t.decimal :old_salary_usd, precision: 14, scale: 2
      t.decimal :new_salary_usd, precision: 14, scale: 2
      t.string :currency
      t.string :reason, null: false
      t.datetime :changed_at, null: false

      t.timestamps
    end
    add_foreign_key :salary_revisions, :fx_rates, column: :currency, primary_key: :currency

    reversible do |direction|
      direction.up do
        execute <<~SQL
          CREATE OR REPLACE FUNCTION prevent_salary_revision_changes()
          RETURNS trigger
          LANGUAGE plpgsql
          AS $$
          BEGIN
            RAISE EXCEPTION 'salary revisions are immutable';
          END;
          $$;

          CREATE TRIGGER salary_revisions_immutable
          BEFORE UPDATE OR DELETE ON salary_revisions
          FOR EACH ROW EXECUTE FUNCTION prevent_salary_revision_changes();
        SQL
      end

      direction.down do
        execute <<~SQL
          DROP TRIGGER IF EXISTS salary_revisions_immutable ON salary_revisions;
          DROP FUNCTION IF EXISTS prevent_salary_revision_changes();
        SQL
      end
    end
  end
end
