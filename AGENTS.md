# Working on the Hilux

- Ship only `hilux/`. Keep the mod ID, dealer ID and vehicle scene path stable for saves. Use the game's dealership for payment and delivery. Never grant a vehicle on load.
- Check the local HOOD vehicle API and controller when updating game compatibility. Keep game files read-only and out of Git. Never commit saves, local paths, user names, logs, credentials or third-party reference images.
- Keep the mesh original. Units are metres, +Z is forward and the wheel names bind to HOOD physics. Preserve the chassis collision shapes and model ownership when packing the scene.
- Copy the mod as described in the README. Test in a disposable solo world with saving disabled. HoodBridge is optional for development. Start the game, wait for the world, check the dealer listing and test distance, insufficient funds, payment, delivery, entry and driving. Inspect the model, cargo bed and logs. Stop the test game afterward.
- Keep the preview under 1 MB. Check the manifest and bump the version for releases. Get maintainer approval before publishing to Steam Workshop.
