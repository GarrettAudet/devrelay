// Deterministic native source rendering; no claim that Structurizr executed.
export function renderWorkspace(model, views) {
  const quote = value => JSON.stringify(value ?? "");
  const ids = new Map(model.elements.map((element, index) => [element.id, `e${index}`]));
  const properties = (indent, id) => [`${indent}properties {`, `${indent}  "devrelay.id" ${quote(id)}`, `${indent}}`];
  function elementLines(element, indent) {
    const keyword = { "software-system": "softwareSystem", container: "container", component: "component" }[element.type];
    if (!keyword) throw new Error(`Unsupported diagram element: ${element.type}`);
    const parent = model.elements.find(value => value.id === element.parentId);
    if (element.type === "component" && parent?.type !== "container") throw new Error(`Component requires container: ${element.id}`);
    if (element.type === "container" && parent?.type !== "software-system") throw new Error(`Container requires system: ${element.id}`);
    const parameters = [element.name, element.description];
    if (element.type !== "software-system") parameters.push(element.technology ?? "");
    return [`${indent}${ids.get(element.id)} = ${keyword} ${parameters.map(quote).join(" ")} {`,
      ...properties(`${indent}  `, element.id),
      ...model.elements.filter(value => value.parentId === element.id).flatMap(child => elementLines(child, `${indent}  `)), `${indent}}`];
  }
  const lines = ['workspace "DevRelay runtime reconciliation" "Proposed architecture; not Gate approved" {',
    "  !identifiers flat", "  !impliedRelationships false", "  model {"];
  for (const root of model.elements.filter(value => !value.parentId)) lines.push(...elementLines(root, "    "));
  for (const relationship of model.relationships) {
    lines.push(`    ${ids.get(relationship.sourceElementId)} -> ${ids.get(relationship.targetElementId)} ${quote(relationship.description)} {`,
      ...properties("      ", relationship.id), "    }");
  }
  lines.push("  }", "  views {");
  for (const view of views) {
    if (!["container", "component"].includes(view.type)) throw new Error(`Unsupported view type: ${view.type}`);
    lines.push(`    ${view.type} ${ids.get(view.scopeElementId)} ${quote(view.viewKey)} {`);
    for (const id of view.elementIds) lines.push(`      include ${ids.get(id)}`);
    lines.push("      autoLayout lr", "    }");
  }
  return [...lines, "  }", "}", ""].join("\n");
}
