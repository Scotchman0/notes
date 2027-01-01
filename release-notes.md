# PATCH NOTES
//Release 6.0.1 (1/1/27)
#minor revision:
~~~
- added function: `-stats|-s` for word count, line count, last modified
- added function: `-lt|latest` for listing notes by modified timestamp (latest at bottom)
- fixed patch update function issue where updates would change version twice (no impact, visual bug)
~~~

//Release 6.0.0 (dec, 2026)
#Major revision updates:
~~~
# - Added note folder handling and subdirectory navigation
# - File renaming and movement
# - File search and grep to be work directory dependent
# - Added multiple new navigational flows and sub-flags
# - versioning reporting
# - Modification of auto-append filetype feature to ignore existing filetypes
# - Modification of auto-complete feature to stop trimming filename extensions if present
# - Preserved legacy file handling behavior to prevent user impacts
# - removed -d! option due to increased risk to data loss and visibility impacts across folders
~~~