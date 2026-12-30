class RemoveChangedAtFromSalaryRevisions < ActiveRecord::Migration[8.1]
  def up
    return unless column_exists?(:salary_revisions, :changed_at)

    remove_column :salary_revisions, :changed_at, :datetime
  end

  def down
    add_column :salary_revisions, :changed_at, :datetime
    execute <<~SQL
      UPDATE salary_revisions
      SET changed_at = created_at
      WHERE changed_at IS NULL
    SQL
    change_column_null :salary_revisions, :changed_at, false
  end
end
