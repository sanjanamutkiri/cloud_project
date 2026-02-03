'''class EnablePgcryptoExtension < ActiveRecord::Migration[8.1]
  def change
  end
end
'''

# db/migrate/XXXXXXXXXX_enable_pgcrypto_extension.rb
class EnablePgcryptoExtension < ActiveRecord::Migration[7.0]
  def change
    enable_extension "pgcrypto" unless extension_enabled?("pgcrypto")
  end
end
