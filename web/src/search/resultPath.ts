import type { SearchDoc } from "./types";

/** Where a search hit opens. Kept apart from query.ts so the dialog does not pull in MiniSearch. */
export function searchResultPath(doc: SearchDoc): string {
  switch (doc.kind) {
    case "guide":
      return `/guide/${doc.id}`;
    case "step":
      return `/guide/${doc.guide}?step=${encodeURIComponent(doc.id)}`;
    case "quest":
      return `/quest/${doc.id}`;
    case "zone":
      return doc.guide ? `/guide/${doc.guide}` : `/overview?zone=${encodeURIComponent(doc.title)}`;
    case "npc":
      return doc.guide ? `/guide/${doc.guide}` : "/overview";
  }
}
