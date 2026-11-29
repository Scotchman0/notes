#### PLANNING AND THOUGHTS #####

# the following can all be handled by $CASE switch or if/statements I think...
notes -l (print all notes)
notes -l <folder-name> (print all notes IN FOLDER)
notes -lf|--list-folders (print folders)
notes -mv <note-name> <folder-name> (move target note to different directory)
notes -d and -d! assume ~/my-notes/ (top-dir) unless inferred with <folder-name>/<name> (still allows autocomplete)
notes -g should grep all dirs by default still
notes -gd|--grep-dir <folder> <string> - should grep for match IN FOLDER
notes -k should search all files still
notes -kd|--search-dir
notes -ns|--namespace|--project|-dir (change default visibility/project focus?)

## should we incorporate a visual select block/file picker mode? (WAY harder... but maybe worth it when cycling between notes?)
notes -v|--visual (open up a separate handler for highlighting folders and files and entering them for edits or printing them?)

# this may need to launch an entirely separate process which I'd prefer not to do since the point is "lightweight"
# update - we can use SELECT HANDLER!

#/// PLANNING CASE UPDATE BLOCK FOR CHANGES///#

okay so - initial 'notes' should launch the same as it ever did - interactive mode should be an optional mode - it should not launch into this config
unless selected directly - OR, with no options presented (which currently does nothing)

notes -i|--interactive
notes ??

Launches into the first menu - which will be directory handling and pathing maybe?
If there is no subdirectories list all the notes in the directory and offer to create a dir?
~~~
Notes - interactive mode
~~~






## SYNTAX DETAILS RELATING TO THE FOLDER SELECT OPTIONS ##

1. Define color profiles:
