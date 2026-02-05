defmodule Lrdock4ct.Repo.Migrations.CreateResources do
  use Ecto.Migration

    def change do
    create table(:resources) do
      add :title, :string, null: false
      add :objective, :text, null: false
      add :description, :text, null: false
      add :type, :string, null: false
      add :materials, :text

      add :requirements, :text
      add :usage_rules, :text
      add :evaluation_method, :text

      add :min_age, :integer
      add :max_age, :integer

      add :duration, :text
      add :author, :string

      add :link, :string
      add :file_path, :string

      add :category_id, references(:categorias, on_delete: :nothing)
      timestamps()
    end

    create index(:resources, [:category_id])


    create table(:resources_subjects, primary_key: false) do
      add :resource_id, references(:resources, on_delete: :delete_all), null: false
      add :subject_id, references(:disciplinas, on_delete: :delete_all), null: false
    end

    create unique_index(:resources_subjects, [:resource_id, :subject_id])

    create table(:resources_languages, primary_key: false) do
      add :resource_id, references(:resources, on_delete: :delete_all), null: false
      add :language_id, references(:linguagens, on_delete: :delete_all), null: false
    end

    create unique_index(:resources_languages, [:resource_id, :language_id])

    create table(:resources_years, primary_key: false) do
      add :resource_id, references(:resources, on_delete: :delete_all), null: false
      add :year_id, references(:anos_escolares, on_delete: :delete_all), null: false
    end

    create unique_index(:resources_years, [:resource_id, :year_id])

    create table(:resources_concepts, primary_key: false) do
      add :resource_id, references(:resources, on_delete: :delete_all), null: false
      add :concept_id, references(:conceitos, on_delete: :delete_all), null: false
    end

    create unique_index(:resources_concepts, [:resource_id, :concept_id])

    create table(:resources_guidelines, primary_key: false) do
      add :resource_id, references(:resources, on_delete: :delete_all), null: false
      add :guideline_id, references(:conceitos, on_delete: :delete_all), null: false
    end

    create unique_index(:resources_guidelines, [:resource_id, :guideline_id])

  end
end
