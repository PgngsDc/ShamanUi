# Manual test plan

Run these checks in a Roblox Studio test place using a LocalScript.

## Window
- [ ] Window appears centered.
- [ ] Dragging the topbar moves the window.
- [ ] Minimize hides the sidebar and content.
- [ ] Restore returns the configured size.
- [ ] Maximize expands the window.
- [ ] Close destroys the ScreenGui.
- [ ] `Window:Toggle()` toggles visibility.

## Navigation
- [ ] First tab is selected automatically.
- [ ] Clicking another tab changes the page.
- [ ] Each tab has its own scroll position and content.
- [ ] Tab list scrolls when there are many tabs.

## Controls
- [ ] Toggle calls callback with boolean.
- [ ] Checkbox calls callback with boolean.
- [ ] Button invokes callback once per activation.
- [ ] Slider respects min, max, and step.
- [ ] Dropdown returns one selected option.
- [ ] MultiDropdown returns a copied array.
- [ ] SearchDropdown filters options.
- [ ] Textbox returns text on focus lost.
- [ ] Numeric Input rejects invalid text.
- [ ] Keybind captures a new key.
- [ ] ColorPicker returns a Color3.
- [ ] RadioGroup returns one selected option.
- [ ] Progress displays the expected percentage.
- [ ] Paragraph text wraps.
- [ ] Image displays a valid asset ID.

## Services
- [ ] Notification appears and dismisses.
- [ ] Config serialization produces JSON.
- [ ] Config adapter errors are returned rather than swallowed.
- [ ] DestroyAll removes all created windows.
