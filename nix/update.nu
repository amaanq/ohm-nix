# Pins sources.json to the release embedded in Astral's latest installer.
def main [] {
   let script = http get --raw https://labs.astral.sh/ohm/install.sh
   let field = {|name| $script | parse --regex ('(?m)^' + $name + '=(\S+)$') | get capture0.0 }

   {
      version: (do $field embedded_version)
      sha256: {
         x86_64-linux: (do $field embedded_archive_sha256_x86_64_unknown_linux_gnu)
         aarch64-darwin: (do $field embedded_archive_sha256_aarch64_apple_darwin)
      }
   }
   | to json --indent 2
   | $in + "\n"
   | save --force ($env.FILE_PWD | path join sources.json)
}
