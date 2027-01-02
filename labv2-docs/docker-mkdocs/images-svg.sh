mkdir -p assets/icons

# Download clean SVG icons via Iconify API (Logos, Devicon, and Simple Icons sets)
curl -fsSL "https://iconify.design" -o docs/assets/icons/azure.svg
curl -fsSL "https://iconify.design" -o docs/assets/icons/gcp.svg
curl -fsSL "https://iconify.design" -o docs/assets/icons/kubernetes.svg
curl -fsSL "https://iconify.design" -o docs/assets/icons/vault.svg
curl -fsSL "https://iconify.design" -o docs/assets/icons/entra-id.svg

# Sanitize for D2: strip any <?xml ...?> or <!DOCTYPE ...> directives that cause D2 bundling errors
sed -i -E 's/<\?xml[^>]*\?>//g; s/<!DOCTYPE[^>]*>//g' assets/icons/*.svg

# Verify all downloaded files are valid SVGs (not HTML error pages)
head -n 1 assets/icons/*.svg
