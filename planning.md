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



# TODO (FOLDER ARCHITECTING)
//completed:
- implement folders (COMPLETE)
- implement search and grep strings with folder handling (COMPLETE)
- implement PRINT with folder handling (COMPLETE)
- implemnet version mapping and patch updates rather than manual cleanup/install between versions (COMPLETE) - patch_handler added
- validate RELEASE and notes_version patching (COMPLETE)
- implement -d! (COMPLETE) (super dangerous - legacy function, left alone to avoid breaking workflows - consider removing)
- implement -del-project (COMPLETE)
- implement -la (list all in tree format) (COMPLETE)
- implment -mv for note management between projects (COMPLETE)
- implement project auto-tabbing from DEFAULT dir and PROJECTS (COMPLETE)
- Fix notes -n and notes -e so that we do not auto-append a filetype if one has been set (COMPLETE)
- merge test.sh with local notes build (COMPLETE)
- update help function (COMPLETE)


//pending:
- post-checks and tests for safety and functionality
- update EXAMPLE NOTE generator - should be called once and never again even if example is deleted
- determine if we want to implement interactive mode?


### FUTURE RELEASE planning...
# recyling bin?
- change -d and -d! to move to ~/trash/ instead of deleting permanently (perhaps a local trash folder for recovery?)
~~~
recycling_bin() {
	# create a recovery dir for deleted notes
	if [ -d $mypath/.recycling ]
	then
		mkdir $mypath/.recycling
	fi
}
# would want to set a 10d retention handler for deleting files in there older than 10d old but give users an option to yank back from the void
# or - no handler at all -indefinite storage, but I expect this will cause problems with search strings showing up from the trash...
# could move stuff to /tmp/ instead maybe?
currently notes uses `rm` - which has no recourse if purged. It's straight gone. 
~~~

# interactive mode/menuing:
- implement interactive folder handling and decide on menuing architecture (maybe save for 6.0.2?) Feature planning?
~~~
this will require some significant planning - if I can get it off the ground before 6.0.1 I'll include, otherwise future patch.
~~~