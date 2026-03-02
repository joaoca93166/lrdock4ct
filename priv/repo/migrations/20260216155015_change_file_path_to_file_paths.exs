defmodule Lrdock4ct.Repo.Migrations.ChangeFilePathToFilePaths do
  use Ecto.Migration

  def change do
    alter table(:resources) do
      remove :file_path
      add :file_paths, {:array, :string}
      add :cover_image_path, :string
    end
  end
end
