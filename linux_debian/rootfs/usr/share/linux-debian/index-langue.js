// Écrit languagepacks.json (l'index des packs de langue de l'éditeur de code).
// L'installation en ligne de commande ne le crée pas, et sans lui l'éditeur reste en anglais.
// Usage : node index-langue.js <dossier du pack> <fichier languagepacks.json>
const fs = require("fs");
const path = require("path");
const [dossier, sortie] = process.argv.slice(2);
const paquet = JSON.parse(fs.readFileSync(path.join(dossier, "package.json"), "utf8"));
const index = {};
for (const langue of (paquet.contributes && paquet.contributes.localizations) || []) {
  const traductions = {};
  for (const t of langue.translations || []) traductions[t.id] = path.join(dossier, t.path);
  index[langue.languageId] = {
    hash: `${paquet.version}-${Date.now()}`,
    extensions: [{ extensionIdentifier: { id: `${paquet.publisher}.${paquet.name}`.toLowerCase() }, version: paquet.version }],
    translations: traductions,
    label: langue.localizedLanguageName || langue.languageName || langue.languageId,
  };
}
fs.writeFileSync(sortie, JSON.stringify(index));
