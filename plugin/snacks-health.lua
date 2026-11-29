-- Snacks runs image dependency checks even when image rendering is disabled.
if not Snacks.config.image.enabled then
  Snacks.image.meta.health = false
end
