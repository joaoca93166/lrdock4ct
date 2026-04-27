defmodule Lrdock4ct.Repo.Migrations.FixResourcesFk do
  use Ecto.Migration

   def up do
    # SUBJECTS
    execute "ALTER TABLE resources_subjects DROP CONSTRAINT IF EXISTS resources_subjects_subject_id_fkey"

    alter table(:resources_subjects) do
      modify :subject_id,
        references(:disciplinas, on_delete: :nothing)
    end

    # LANGUAGES
    execute "ALTER TABLE resources_languages DROP CONSTRAINT IF EXISTS resources_languages_language_id_fkey"

    alter table(:resources_languages) do
      modify :language_id,
        references(:linguagens, on_delete: :nothing)
    end

    # YEARS
    execute "ALTER TABLE resources_years DROP CONSTRAINT IF EXISTS resources_years_year_id_fkey"

    alter table(:resources_years) do
      modify :year_id,
        references(:anos_escolares, on_delete: :nothing)
    end

    # CONCEPTS
    execute "ALTER TABLE resources_concepts DROP CONSTRAINT IF EXISTS resources_concepts_concept_id_fkey"

    alter table(:resources_concepts) do
      modify :concept_id,
        references(:conceitos, on_delete: :nothing)
    end

    # GUIDELINES
    execute "ALTER TABLE resources_guidelines DROP CONSTRAINT IF EXISTS resources_guidelines_guideline_id_fkey"

    alter table(:resources_guidelines) do
      modify :guideline_id,
        references(:conceitos, on_delete: :nothing)
    end
  end

  def down do
    # Repor comportamento antigo (delete_all)

    alter table(:resources_subjects) do
      modify :subject_id,
        references(:disciplinas, on_delete: :delete_all)
    end

    alter table(:resources_languages) do
      modify :language_id,
        references(:linguagens, on_delete: :delete_all)
    end

    alter table(:resources_years) do
      modify :year_id,
        references(:anos_escolares, on_delete: :delete_all)
    end

    alter table(:resources_concepts) do
      modify :concept_id,
        references(:conceitos, on_delete: :delete_all)
    end

    alter table(:resources_guidelines) do
      modify :guideline_id,
        references(:conceitos, on_delete: :delete_all)
    end
  end
end
