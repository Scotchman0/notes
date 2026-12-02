#!/bin/bash
# function wrap testing for a notes local build

RELEASE=v6.0.1


CONFIG=./testing.conf #define conf in local directory ( would point to ~/.notes.conf upstream )
#source it:
. $CONFIG #the conf file that is auto-generated with definitions
package=test.sh #force call it test.sh to avoid conflicting names


#first time run block:

example_note_gen () {
# setting up ~/my-notes/example document with some general syntax help
# only called during first_run so as not to repeatedly re-touch this file or overwite paths later.
cat <<'EOF' > ./testfile.txt

welcome to notes!
note's options are modifiable in the ~/notes.conf file, which can be edited or changed with `notes --settings`
by default, notes opens with `$cat`, but you can use `$less` or other text programs including libreoffice or sublimetext to edit or view your files.

Here are a few ways to get started with notes:
First - check the help screen: `notes --help` for usage commands

You can edit an existing note or create a new note with `notes -n|--new|-e|--edit <note_name>`. If the file with that name exists,
it will be opened in the editor, otherwise a new file with that name will be created.
The default editor is `vi` for compatability - but this can be changed in the settings to your preferred writing tool accessible in your path.

You can grep for strings you've written in your notes with some trailing contexts - accepts quoted strings:
To see an example of how this works - try the command: `notes -g query`.
Which grants you two lines of additional output in the log
along with the file name so you can find this file again where the string was matched.

You can also search for notes that include the string without all the text - try the command: `notes -k testlog`
which should return the name of this file as it's the only one with that word in it so far.

Notes supports tab autocompletion and therefore you can tab complete note name commands (in refreshed shell sessions) like:
notes e<tab> --autocompletes to--> "notes example"

List all your notes with `notes -l|--list`

In order to enable autocompletion, you must add to your bashrc profile (or other shell profile) the following line:
`. ~/.notes.conf` to source the notes config file and then restart the shell session.

Feel free to modify this file with `notes -e example` or delete it with `notes -d example` and have fun using notes
Don't forget you can modify the options at any time with `notes --settings`

Thanks for using notes!
EOF
}

patch_handler() {
  #evaluate if ~/.notes.conf has a matching VERSION var - and if it does - no action, if it doesn't - update with new ~/.notes.conf
  #and set the variables back if user has modified them to avoid breaking workflow
  #stash existing variables:
  TEMP_PATH=$mypath
  TEMP_READER=$myreader
  TEMP_EDITOR=$myeditor
  TEMP_EXTENSION=$notes_extension
  TEMP_WORKDIR=$workdir
  update_config
  #re-set variables:
  sed -i "/^mypath=/c\mypath=$TEMP_PATH" $CONFIG
  sed -i "/^myreader=/c\myreader=$TEMP_READER" $CONFIG
  sed -i "/^myeditor=/c\myeditor=$TEMP_EDITOR" $CONFIG
  sed -i "/^workdir=/c\workdir=$TEMP_WORKDIR" $CONFIG
  sed -i "/^notes_extension=/c\notes_extension=$TEMP_EXTENSION" $CONFIG
  echo "notes has been updated to $RELEASE"
}



update_config() {
cat <<'EOF' > $CONFIG
# Notes configuration file (can be edited directly or with `notes --settings`)
# changing the below values will modify the 'notes' command behavior

#---------VARIABLE DEFINITIONS--------

# Default Directory for Notes storage (leave out trailing slash on target dir):
mypath=~/my-notes

# Default Working directory (set null by default) will be dynamically updated by notes during use for context mapping
workdir=

# Default editor for creating new notes with -n option (set to vi for most common compatability but accepts any file editor in your path)
# examples: vi, vim, nano, subl, libreoffice
myeditor=vi

# Default Display handler (How do you want your notes to be presented to you for viewing?)
# examples: cat, less, more, glow, firefox
myreader=cat

# Default Filetype extension: (accepts .md|.log|.txt etc) Set to null by default so you can name files explicitly during creation or skip entirely
# when unset - notes are named as filename with no extension, but are just text files and can be renamed or opened with any reader
notes_extension=''

# Default notes display behavior - trims the start of the path when reporting file names with '-k'
# set to '' (null) to have notes print the full filepath of the file instead.
pathlength="$(echo $mypath/ | wc -m)"

# the below line is used for auto-completion with tabbing. to enable this feature add the string:
# '. ~/.notes.conf' 
# to the end of your ~/.bashrc or ~/.zshrc file - for example: 
# $echo '. ~/.notes.conf' >> ~/.bashrc

#------Do Not Modify These Lines-----
complete -W "$(q=($mypath/*); sed 's@\.md @ @g' <<<${q[@]##*/})" notes
complete -W "$(q=($mypath/$workdir/*); sed 's@\.md @ @g' <<<${q[@]##*/})" notes
#------Do Not Modify These Lines-----
EOF

#inject current version into the config:
if [ -z $notes_version ] 
  then
  echo notes_version=$RELEASE >> $CONFIG
fi
  
# placing this inside the first_run function means it shouldn't check for the note: 'example' every time we fire
# but also if the example note exists, we shouldn't touch it - this function might be called again on patch update day
# possible impact - deletion of "example note" and subsequent update may re-inject this demo note. Consider removing.
  EXAMPLE_NOTE=~/my-notes/example
if [ ! -f "$EXAMPLE_NOTE" ]; then
   example_note_gen
   echo "created an initial setup note in ~/my-notes/example"
fi
}

first_run() {
# generate initial conf file + default values for editing later (but will still work if user cancels script at this point)
touch $update_config
mkdir ./local-notes
update_config
}


######============ INTERACTIVE HANDLING/* ==========#####

#colors
COLOR_BLACK=0
COLOR_RED=1
COLOR_GREEN=2
COLOR_YELLOW=3
COLOR_BLUE=4
COLOR_MAGENTA=5
COLOR_CYAN=6
COLOR_WHITE=7
COLOR_OFF=9
FG_BLACK=$(echo -e "\033[3${COLOR_BLACK}m")
FG_RED=$(echo -e "\033[3${COLOR_RED}m")
FG_GREEN=$(echo -e "\033[3${COLOR_GREEN}m")
FG_YELLOW=$(echo -e "\033[3${COLOR_YELLOW}m")
FG_BLUE=$(echo -e "\033[3${COLOR_BLUE}m")
FG_MAGENTA=$(echo -e "\033[3${COLOR_MAGENTA}m")
FG_CYAN=$(echo -e "\033[3${COLOR_CYAN}m")
FG_WHITE=$(echo -e "\033[3${COLOR_WHITE}m")
FG_OFF=$(echo -e "\033[3${COLOR_OFF}m")
BG_BLACK=$(echo -e "\033[4${COLOR_BLACK}m")
BG_RED=$(echo -e "\033[4${COLOR_RED}m")
BG_GREEN=$(echo -e "\033[4${COLOR_GREEN}m")
BG_YELLOW=$(echo -e "\033[4${COLOR_YELLOW}m")
BG_BLUE=$(echo -e "\033[4${COLOR_BLUE}m")
BG_MAGENTA=$(echo -e "\033[4${COLOR_MAGENTA}m")
BG_CYAN=$(echo -e "\033[4${COLOR_CYAN}m")
BG_WHITE=$(echo -e "\033[4${COLOR_WHITE}m")
BG_OFF=$(echo -e "\033[4${COLOR_OFF}m")
FG_INFO=$(echo -e "${FG_CYAN}")
FG_DANGER=$(echo -e "${FG_RED}")
FG_WARNING=$(echo -e "${FG_YELLOW}")
FG_SUCCESS=$(echo -e "${FG_GREEN}")
BG_INFO=$(echo -e "${BG_CYAN}")
BG_DANGER=$(echo -e "${BG_RED}")
BG_WARNING=$(echo -e "${BG_YELLOW}")
BG_SUCCESS=$(echo -e "${BG_GREEN}")

# Define menu colors
MENU_FG_COLOR=${FG_WHITE}
MENU_BG_COLOR=${BG_CYAN}
MENU_HIGHLIGHT_FG_COLOR=${FG_CYAN}
MENU_HIGHLIGHT_BG_COLOR=${BG_BLACK}

# Define menu title colors
MENU_TITLE_FG_COLOR=${FG_BLACK}
MENU_TITLE_BG_COLOR=${BG_GREEN}

# Define menu width
MENU_WIDTH=50

# Define menu title padding
MENU_TITLE_PADDING=4

MENU_TITLE_LENGTH=${#MENU_TITLE}
if [[ $MENU_TITLE_LENGTH -gt $MENU_WIDTH ]]; then
    MENU_WIDTH=$MENU_TITLE_LENGTH
fi
MENU_TITLE_LENGTH=$((MENU_TITLE_LENGTH + MENU_TITLE_PADDING * 2))
if [[ $MENU_TITLE_LENGTH -gt $MENU_WIDTH ]]; then
    MENU_WIDTH=$MENU_TITLE_LENGTH
fi



#MAIN MENU SHOULD PRESENT THE CURRENT WORKDIR
# Menu options should default select the first entry in whatever list.
selected=0  # Index of the selected menu item

# Function to display the menu
display_menu() {
    clear
    local term_width=$(tput cols)
    local start_col=$(( (term_width - MENU_WIDTH) / 2 ))
    local padding=$((MENU_WIDTH - MENU_TITLE_LENGTH))
    local filler=$(printf '%*s' "$padding" '')
    local title_filler=$(printf '%*s' "$MENU_TITLE_PADDING" '')
    printf "\n\n"  # Add two empty rows above the menu title
    printf "%${start_col}s" ""
    echo -e "${MENU_TITLE_BG_COLOR}${MENU_TITLE_FG_COLOR}${title_filler}${MENU_TITLE}${title_filler}${FG_OFF}${BG_OFF}"
    for i in "${!TARGET_OPTIONS[@]}"; do
        local padding=$((MENU_WIDTH - ${#TARGET_OPTIONS[$i]} - 4))
        local filler=$(printf '%*s' "$padding" '')
        if [[ $i -eq $selected ]]; then
            printf "%${start_col}s" ""  # Align to center
            echo -e "${MENU_HIGHLIGHT_BG_COLOR}${MENU_HIGHLIGHT_FG_COLOR} > ${TARGET_OPTIONS[$i]} $filler ${FG_OFF}${BG_OFF}"
        else
            printf "%${start_col}s" ""  # Align to center
            echo -e "${MENU_BG_COLOR}${MENU_FG_COLOR}   ${TARGET_OPTIONS[$i]} $filler ${FG_OFF}${BG_OFF}"
        fi
    done
}

# Capture keypresses when called by a menu type:
# minimum definitions needed in a menu: OPTION# and OUTCOME# matching strings and functions to call
interactive_press_loop(){
# Disable word wrapping ## FEATURE DISABLED BC ctrl+c leaves the option in place (annoying)
#echo -e "\033[?7l"
# Hide cursor ## FEATURE DISABLED BC ctrl+c leaves the option in place (annoying)
#echo -e "\033[?25l"
while true; do
    display_menu
    read -rsn1 key  # Read a single key
    if [[ $key == $'\x1b' ]]; then
        read -rsn2 key  # Read the next two characters
        if [[ $key == "[A" ]]; then  # Up arrow
            ((selected--))
            if [[ $selected -lt 0 ]]; then
                selected=$((${#TARGET_OPTIONS[@]} - 1))
            fi
        elif [[ $key == "[B" ]]; then  # Down arrow
            ((selected++))
            if [[ $selected -ge ${#TARGET_OPTIONS[@]} ]]; then
                selected=0
            fi
        fi
    elif [[ $key == "" ]]; then  # Enter key
    	# CASE OPTIONS NOT DEFINED BY A MENU CALL DO NOT DISPLAY - 
    	# Buffer 10 menu options for future use:
        case ${TARGET_OPTIONS[$selected]} in
            "${OPTION1}")
                echo "You selected $OPTION1"
                OUTCOME1
                ;;
            "${OPTION2}")
                echo "You selected $OPTION2"
                OUTCOME2
                ;;
            "${OPTION3}")
                echo "You selected $OPTION3"
                OUTCOME3
                ;;
            "${OPTION4}")
            	echo "You selected $OPTION4"
            	OUTCOME4
            	;;
            "${OPTION5}") 
            	echo "You selected $OPTION5"
            	OUTCOME5
            	;;
            "${OPTION6}") 
            	echo "You selected $OPTION6"
            	OUTCOME6
            	;;            	            	
            "${OPTION7}") 
            	echo "You selected $OPTION7"
            	OUTCOME7
            	;;
            "${OPTION8}") 
            	echo "You selected $OPTION8"
            	OUTCOME8
            	;;
            "${OPTION9}") 
            	echo "You selected $OPTION9"
            	OUTCOME9
            	;;
            "${OPTION10}") 
            	echo "You selected $OPTION10"
            	OUTCOME10
            	;;            	            	            	
            "${EXITCALL}")
                echo "Exiting..."
                #echo -e "\033[?7h"  # Re-enable word wrapping //feature disabled
                #echo -e "\033[?25h"  # Show cursor //feature disabled
                exit 0
                ;;
        esac
        read -p "Press any key to continue..." -n1
    fi
done
}


#menu options:
#We should have sub-menues wrappered in function blocks for different contexts -
#layout the options here. We should display the current project context
#we should list the files that are in that project
#we should offer a search and grep
#we should display folder groups and tag groups.



#variables:
# set the current work directory context to the toplevel mypath unless specified by the user


##TODO: Fix this menuing solution for interactive mode + plugin to the CLI flags

#####======= MAIN MENU /* ========#####
# DEFAULT INTERACTIVE SHELL TOP LEVEL MENU:
MAIN_MENU(){ 
MENU_TITLE="Current project directory: $mypath/$workdir"

#define selection outcomes and next-flows:
OPTION1="folder_manager"
#what happens when OPTION1 is selected?
OUTCOME1(){
	echo "we would have opened up the folder manager just now"
}

OPTION2="tag manager"
#what happens when OPTION2 is selected?
OUTCOME2(){
	echo "we would have opened up tagging handler"
}

OPTION3="change directory"
#what happens when OPTION3 is selected?
OUTCOME3(){
	echo "we would show the dir structure and select projects"
}

EXITCALL="exit interactive mode" ##include me in every menu to ensure we can exit the interactive mode cleanly
TARGET_OPTIONS=("$OPTION1" "$OPTION2" "$OPTION3" "$EXITCALL")
interactive_press_loop
}
#####======= */ MAIN MENU  ========#####


########============ */ INTERACTIVE HANDLING SECTION END ============#########

auto_complete() {
  # #would you like to enable tab completion?
  echo "would you like to enable tab completion? (recommended) (y/n)" 
  read option
  case $option in
    y|Y) clear
         echo "in a separate terminal window run the following line to append your ~/.bashrc or ~/.zshrc profile"
         echo ""
         echo 'echo ". ~/.notes.conf" >> ~/.bashrc'
         echo ""
         echo "this will reference the conf file where a completion line is ready formatted for tab completion on shell launch"
         echo "press return when ready to continue (then close/open a new shell)"
         read placeholder
         clear
      ;;
    n|N) echo "no worries, you can always complete later - see 'notes --help' or readme on how to append your bashrc with correct syntax"
      ;;
    *) echo "non y/n answer received, defaulting to no change"
      ;;
    esac
}

help_block(){
cat <<EOF
$package - your local library of quick notes

notes are currently being saved in $mypath
The below options can be set by running 'notes --settings' or editing the file: ~/.notes.conf

Editing Variables are currently set to:
Current Editor="$myeditor"
Current Reader="$myreader"
Current file extension auto-appended to all notes:"$notes_extension" #null by default

USAGE:

$package {options} [target-note-name]
[target-note-name] is always a string

OPTIONS:

    -h, --help                show brief help
    
    //PROJECT NAVIGATION COMMANDS:
    -l, --list                list note titles for current project target project
    (-ls|--list-notes)

    -la,                      list note titles in all projects (may be noisy depending on note density)
    (--list-all)

    -lp,                      list all available projects
    (--projects|-lf|-ld|--list-folders|--list-directories)

    --project                 change to a target project or create a new project (equivalent)
    (--new-project)           accepts '..' as target project-name when in a sub-project to return to project default

    --del-proj                delete project (cannot delete project default, cannot delete project with notes remaining)
    (--delete-project|--rmdir)

    //FILE SEARCH COMMANDS:
    -g                        greps quoted string match + 2 lines appended output (uses '-i' option by default)
    (--grep)

    -k                        searches for string match (use quotes) and displays note titles with positive hit in local project
    (--search)


    //FILE EDITING AND MANAGEMENT COMMANDS:
    -n,                       opens $myeditor in ${mypath}/<note_name> (sets a filetype extension if set in settings)
    (--new)

    -e                        opens $myeditor in ${mypath}/<note_name> but does not append a filetype extension
    (--edit)

    -d                        deletes note: notes -d <note_name> --> (ask to confirm=true)
    (--delete)

    -d!                       delete without asking. (NOTE - USE CAUTION - DELETED NOTES CANNOT BE RECOVERED)
    (--delete!)               *depreciated - will be removed in a future release

    -p                        prints content of note directly to stdout via 'cat' for copy/paste from the shell
    (--print)

    -v                        prints the current version of the software
    (--version)

    --settings                opens the settings panel and allows modification of the default configuration/experience


    //USAGE EXAMPLES:
    # open a file with your default reader: currently set to $myreader
    $package example #open the note named 'example' for viewing.

    # grep for a string in existing notes:
    $package -g 'welcome' #greps for existing notes with the word 'welcome' + two subsequent lines for context and the note name

    # search for a string in current project (or sub-project if in default and you include project-name):
    $package -k 'welcome' #searches for string match within target notes in available project and returns note name hits.

    # create a new note or edit an existing note
    $package -n new_note # runs $myeditor at ${mypath}/new_note

    # change target directories for work contexts:
    $package --project my_book #changes to existing directory $mypath/my_book or prompts to create it

    # list available projects available to work in:
    $package --projects #prints list of available projects including default which is top-level

    # delete a project:
    $package --del-proj drafting #checks to determine if project drafting is empty, if it is, prompts for deletion of folder

    # move a note from project A to project B:
    (while in project "drafts")
    $package -mv first_draft.md editing_project #moves file first_draft.md to project "editing_project"
    (while in project default, moving a file from folder "drafts")
    $package -mv drafts/first_draft.md editing_project #moves target file from subdirectory drafts/ to target subdirectory editing_project

    # print a file to stdout (cat the contents of the file for piping elsewhere)
    $package -p <note-name> #overrides reader settings and sends content to STDOUT

    # print version settings:
    $package -v
    
    to enable autocompletion, add the line: '. ~/.notes.conf' to your bashrc profile
    to learn more, try the command: 'notes example'

EOF
}

reload_autotab() {
  #function that exists only to re-load the config file without exiting the session
  #workaround for now - advise user to run a command
  #TODO - improve this handler
  #alias notes='source ~/.notes.conf && ~/usr/bin/notes' #setting an alias to auto-source works - exploring this for later.
  if [[ ! $(which notes | grep "&&") ]] # user has not yet set up an alias
    then
      echo "Project context change requires a refresh to auto-tab - run the command: '. $CONFIG'" or re-open the shell 
      echo "to refresh automatically set up aliasing by adding to your ~/.bashrc file to reference notes with a context reload first:"
      echo "alias notes='. ~/.notes.conf && notes'"
    fi
}

########===============PRIMARY SCRIPT CALL LOGIC BELOW THIS LINE ======================############

if [ ! -f "$CONFIG" ]; then
   first_run
   auto_complete
   echo "establishing default settings in ~/.notes.conf and creating default save directory in ~/my-notes"
   echo ""
   echo "try notes -h or 'notes example' for getting started"
fi

#FEATURE IMPLEMENTED - PATCH HANDLER:
#inject current version and update the config unless it's already matching (e.g. patch versus install)
#we've already run first_run at this point so we can evaluate here safely.
if [[ $notes_version != "$RELEASE" ]]
  then
    patch_handler 
fi

###===============LOGICAL CASE/CALL HANDLER===================###

# run script
while test $# -gt 0; do #general while loop to lock behavior surrounding case options. 
  case "$1" in
    -h|--help) 
    	#TODO - UPDATE HELP
      shift
      help_block
      break
      ;;
    -i|--interactive)
    	#TODO - IMPLEMENT FEATURE
    	shift
    	MAIN_MENU ##launch point? - sub-menus called from there?
      ;;
    -g|--grep) #cat's inexact match + 2 following lines on context. uses -w flag to ensure word match to escape partial-string match.
      #usage: notes -g "<string>" --> pulls matching phrase + 2 appended lines from existing notes + lists note name
      #FEATURE IMPLEMENTED
      shift
      if [ ! $workdir ] #workdir unset, therefore referencing DEFAULT (Should we set default explicitly or assume null?)
          then #search the default directory RECURSIVELY to call all projects:
        	grep -i -A 2 -r -w "$@" $mypath/* 2>/dev/null | cut -c $pathlength- 
          else #search the workdir directory only
          	echo "you are currently string-matching files only in project $workdir - change to default: '($package --project default)' search again for global search"
          	grep -i -A 2 -w "$@" $mypath/$workdir/* 2>/dev/null | cut -c $pathlength- 
        fi
      shift
      ;;
    -n|--new) #create new note or edit existing note (*if specify exact note name)
       #usage: notes -n new_note_<date> --> creates a new file and opens it with selected editor (vim/nano)
      shift #escape -n
      # FEATURE IMPLEMENTED
      if [ ! $workdir ] #no workdir specified, create note at default/top-level
        then
      	  $myeditor $mypath/"$@""$notes_extension"
        else #workdir is specified, create target file in target project
      	  $myeditor $mypath/$workdir/"$@""$notes_extension"
      fi
      break #escape case
      ;;
    -e|--edit) #edit existing note
    	#FEATURE IMPLEMENTED
       #usage: notes -e tcpdump_examples --> opens editor selection (vim/nano) on existing file.
      shift

      if [ ! $workdir ] #no workdir specified, create note at default/top-level
        then
      	  $myeditor $mypath/"$@""$notes_extension"
        else #workdir is specified, create target file in target project
      	  $myeditor $mypath/$workdir/"$@""$notes_extension"
      fi
      break #needed?
      ;;
    -l|-ls|--list|--list-notes) #list all note names for reference (useful when you've created new notes and haven't refreshed session for tab-complete)
       #usage: notes -l --> list all notes
       #FEATURE IMPLEMENTED
       #if a folder name is specified - list files in that dir - use color and group directories at the top
       if [ -z $workdir ]; # if workdir variable is not set, then check top-level and sub-dirs as specified:
       then
         ls --color --group-directories-first $mypath/$2 # call the sub-dir if specified
       else
       	echo "you are currently in project $workdir - displaying only local notes. Change project to default to see more or use -la"
       	 ls --color --group-directories-first $mypath/$workdir
       fi
        break
      ;;
    -la|--list-all) # list all notes in tree format (can be noisy)
       ls --color --group-directories-first -R $mypath/
       break
      ;;
    -lp|-lf|-ld|--list-folders|--list-directories|--projects) ## Acquire folder names for navigation:
    	# usage notes -lf <folder-name> --> list notes in folder
    	#FEATURE IMPLEMENTED
    	echo "Top level project directory: (default) at $mypath - listing nested projects:"
    	echo "Projects:"
    	echo "default"
        # check the toplevel path for folders, then share the penultimate entry (NF-1) (NF is last) so we get folder names regardless of path length
        for i in $(ls -d --color $mypath/*/); do echo $i | awk -F "/" {'print $(NF-1)'}; done 
        break
      ;;
    --project|--new-project) #workdir defined
    	#FEATURE IMPLEMENTED
    	# define which project you want to work in, if folder doesn't exist, prompt to create one
    	# if project name is left blank, report where we are, if project name is 'default' return to top-level
    	# if project name is specified, move into it
    	# evaluate if a project name is specified:
    	if [ ! -z "$2" ] #if arg is NOT null (arg is sent)
    	then
    		if [[ "$2" == "default" || "$2" == ".." ]] #evaluate if the project name is default
    		  then #if it is 'default'
    		  	echo "setting project to default (top level directory) at $mypath"
    		  	workdir=""
    		  	# set the persistent workdir in the .conf file for persistent project handling (here return to null):
    		  	sed -i "/^workdir=/c\workdir=$workdir" $CONFIG
    		  	reload_autotab #re-load the config for auto-completion
    		  	break
    		  else
				if [ ! -d $mypath/$2 ];
				  then
					echo "project $2 not found, create it? (Y/n)"
					read option
					case $option in
						y|Y) 
						echo "new project created, changing workdir to new project"
						mkdir $mypath/${2}
						workdir="$2"
						# set the persistent workdir in the .conf file for persistent project handling
						sed -i "/^workdir=/c\workdir=$workdir" $CONFIG
						reload_autotab #re-load the config for auto-completion 
						break
						;;
						n|N) 
						echo "project not created, cancelling project change"
						break
						;;
						*) 
						echo "non Y/N response returned, cancelling project change"
						break
						;;
					esac
				  else #project is found
					workdir="$2" 
					echo "changed workdir to $workdir"
					# set the persistent workdir in the .conf file for project handling
					sed -i "/^workdir=/c\workdir=$workdir" $CONFIG
					reload_autotab #reload the config for auto-completion
					break
				fi
			fi
    	else #arg 2 is null
    		if [ ! -z $workdir ]
    		  then
    		  echo "current project is: $workdir"
    		  echo "to return to top-level workspace run: $package --project default (reserved folder name)"
    		  break
    		else
    			echo "current project is $mypath (default)"
    			echo "change directory contexts with: $package --project <project-name>; return to default project with: $package --project default"
    			break 
    		fi
    	fi
      ;;
    -del-proj|--delete-project|--rmdir)
      	# TODO - implement project deletion
      	# evaluate if directory is clear - if it is - ask to delete folder, if it is not, inform notes need to be moved
        if [ ! -z "$2" ] #if arg is NOT null (arg is sent)
    	  then
    		if [ "$2" != "default" ] #evaluate if the project name is default
    		  then #if it is not 'default' (valid sub-project that can be cleaned)
    		  	if [ "$(ls -A $mypath/$2 | wc -l )" -eq 0 ]
    		  	  then  #if it IS empty
    		  	  	echo "target project $2 is empty, and can be deleted - proceed? (y/n)"
    		  	  	read answer
    		  	    case $answer in
    		  	      y|Y) 
    		  	      	rmdir $mypath/"$2"
    		  	      	echo "directory $mypath/$2 deleted"
    		  	      	if [ $workdir = "$2" ] ## determine if workdir was set to the deleted project and if so - clear it.
    		  	      	then 
    		  	          echo "workdir was set to removed project, changing project to default at $mypath"
    		  	          workdir=""
    		  	          # set the persistent workdir in the .conf file for persistent project handling (here return to null):
    		  	          sed -i "/^workdir=/c\workdir=$workdir" $CONFIG
    		  	          reload_autotab #re-load the config for auto-completion
    		  	        fi
    		  	      	break
    		  	      	;;
    		  	      n|N)
    		  	      	echo "aborting"
    		  	      	break
    		  	      	;;
    		  	      esac
    		  	  else #project is NOT empty:
    		  		echo "project is not empty, cannot delete - files found:"
    		  		ls $mypath/"$2"/
    		  		break 
    		  	fi
    		  else #project name is default (not allowed)
    		  	echo "cannot delete default project $mypath"
    		  	break
    		  fi
    	  else #arg is null
    	    echo "please specify a project name to remove"
    	    break 
    	fi
      ;;
    -k|--search) #search for string and provide note name of notes that match string for review (man search functionality)
    	#FEATURE IMPLEMENTED
        #usage: notes -k tcpdump --> list notes that include keyword IN the note contents, not just note-name
        shift
        if [ ! $workdir ] #workdir unset, therefore referencing DEFAULT (Should we set default explicitly or assume null?)
          then #search the default directory RECURSIVELY to call all projects:
        	grep -i -l -r "$@" $mypath/* 2>/dev/null | cut -c $pathlength- 
          else #search the workdir directory only
          	echo "you are currently searching only in project $workdir - change to default: '($package --project default)' search again for global search"
          	grep -i -l "$@" $mypath/$workdir/* 2>/dev/null | cut -c $pathlength- 
        fi
        break
        ;;
    -d|--delete) #delete and ask
      #FEATURE IMPLEMENTED
      #usage: notes -d <notename> --> delete file but ask for confirmation before execution of rm.
      shift
      if [ ! $workdir ]
      then
      	if [ -f $mypath/$@ ] #confirm file exists with this name in this project
      	then
		  	echo "currently in default project $mypath"
		    echo "delete $mypath/'$@'? (y/n)"
		    read answer
		    case $answer in
		      y|Y)
		        rm $mypath/"$@"
		        shift
		        echo "deleted!"
		        ;;
		      n|N)
		        shift
		        echo "cancelled delete"
		        exit 1
		        ;;
		    esac
		  else
		  	echo "note named $@ not found in this project, check visible notes with '$package -l'"
		    exit 1
		fi
	  else #file not found in this project
	  	if [ -f $mypath/$workdir/$@ ]
	  	then
		    echo "currently in project $workdir"
		  	echo "delete $workdir/'$@'? (y/n)"
		  	read answer
		  	case $answer in
		      y|Y)
		        rm $mypath/$workdir/"$@"
		        shift
		        echo "deleted!"
		        ;;
		      n|N)
		        shift
		        echo "cancelled delete"
		        exit 1
		        ;;
		    esac
		else
		  	echo "note named $@ not found in this project, check available notes with '$package -l'"
		fi
      fi
      break
      ;;
    -mv|--move|--mv)
    	# TODO - Implement note migration/organizing 
    	# CURRENT ACTION ITEM - FIX WHAT HAPPENS IF $3 (project name) is NULL - NEED IF HANDLERS and an option to send to default
    	#usage $package -mv <filename> <target-project>
    	# confirm target note name, destination folder, execute move
    	if [ ! $workdir ] #workdir is unset - at top level default:
    	  then
    	  	echo "currently in project default at $mypath - to move files from project A to project B, specify the origin project name:"
    		echo "for example: $package -mv <project1>/<note-name> <project2>"
    		echo "otherwise, change project context and export from there: $package -mv <note-name> <target-project>"
    		echo ""
	    	if [ -f $mypath/$2 ] #confirm find the file
	    	  then
	    	  	if [ ! -z $3 ] #confirm $3 is not null
	    	  	  then
	    	  	  	if [[ $3 == "default" ]] #assume top-level
	    	  	  	  then echo "confirm move of note $2 to target project default: $mypath ?"
	    	  	  	  read answer
	    	  	  	  case $answer in
	    	  	  	  y|Y)
	    	  	  	  	mv $mypath/$2 $mypath/ ##do we need workdir referencing? ...yes apparently
	    	  	  	  	echo "note $2 relocated to project $3"
	    	  	  	  	#ls $mypath/$3/ | grep $2 # this only works if we don't specify the path from top dir
	    	  	  	  	break 
	    	  	  	  	;;
	    	  	  	  n|N)
	    	  	  	  	echo "aborting note move"
	    	  	  	  	;;
	    	  	  	  esac
	    	  	  	else #if $3 is anything else - evaluate pathing:
			    		if [ -d $mypath/$3 ] #confirm find the target dir exists ## ^^^
			    		  then
			    			echo "confirm move of note $2 to target project $3?"
			    			read answer
			    			case $answer in
			    			y|Y)
			    				mv $mypath/$2 $mypath/$3/
			    				echo "note $2 relocated to project $3"
			    				#ls $mypath/$3/ | grep $2 # this only works if we don't specify the path from top dir
			    				break 
			    				;;
			    			n|N)
			    				echo "aborting note move"
			    				break
			    				;;
			    			esac
			    		else #target dir not found
			    			echo "target project $3 not found - verify spelling of project name"
			    			break
			    		fi
			    	fi
		    	else #folder is null
		    		echo "folder name not specified - please specify 'default' for top-level directory moves to $mypath"
		    		break
		    	fi
	    	else #file name not found
	    		echo "note name $2 not found - you are currently in project $mypath/$workdir - check path and spelling"
	    		break 
	          fi
	    else #workdir IS set - evaluate local: ##========## HANDLING STARTS HERE FOR WORKDIR BEHAVIOR - SAME AS ABOVE BUT LOCAL
	      echo "currently in project: $workdir - to move a file out of a DIFFERENT project - change to that project first and export, OR move to 'default' and include path"
	      echo "for example: $package -mv <project>/<note> <target-project>"
	      echo ""
	      	if [ -f $mypath/$workdir/$2 ] #confirm find the file locally in this project
	      	then
	      	  if [ ! -z $3 ] #confirm $3 is not null
	      	    then
		      	  if [[ $3 == "default" ]] #assume top-level
		    	    then echo "confirm move of note $2 to target project default: $mypath ?"
	    	  	  	  read answer
	    	  	  	  case $answer in
	    	  	  	  y|Y)
	    	  	  	  	mv $mypath/$workdir/$2 $mypath/ #ship file from local project to default.
	    	  	  	  	echo "note $2 relocated to project $3"
	    	  	  	  	#ls $mypath/$3/ | grep $2 # this only works if we don't specify the path from top dir
	    	  	  	  	break 
	    	  	  	  	;;
	    	  	  	  n|N)
	    	  	  	  	echo "aborting note move"
	    	  	  	  	break
	    	  	  	  	;;
	    	  	  	  esac
	    	  	  	else #if $3 is anything else, evaluate pathing:
	    	  	  		if [ -d $mypath/$3 ] #confirm find the target dir exists ## ^^^
	    	  	  		  then
	    	  	  			echo "confirm move of note $2 to target project $3?"
	    	  	  			read answer
	    	  	  			case $answer in
	    	  	  			y|Y)
	    	  	  				mv $mypath/$workdir/$2 $mypath/$3/
	    	  	  				echo "note $2 relocated to project $3"
	    	  	  				#ls $mypath/$3/ | grep $2 # this only works if we don't specify the path from top dir
	    	  	  				break 
	    	  	  				;;
	    	  	  			n|N)
	    	  	  				echo "aborting note move"
	    	  	  				break
	    	  	  				;;
	    	  	  			esac
		    	else #target dir not found
		    		echo "target project $3 not found - verify spelling of project name"
		    		break
		    	  fi
		      fi
	      else #folder is null
	        echo "folder name not specified - please specify 'default' for top-level directory moves to $mypath"
	    	break
	    fi
      else #file name not found
        echo "note name $2 not found - you are currently in project $mypath/$workdir - check path and spelling"
        break 
        fi
    break
    fi
    break
      ;;
    -d!|--delete!) #delete without asking (DANGEROUS)
    	#TODO - FIX THIS FUNCTION (NOT WORKING)
     #usage: notes -d! <notename> --> immediate deletion of file selected at path if found.
        shift
        if [ ! $workdir ]
           then
           	if [ -f $mypath/$@ ] #confirm file exists with this name in this project
           	then
           		echo "would delete here - testing"
     		        rm $mypath/"$@" ##TODO - CHANGE THIS TO POINT AT TRASH FOLDER
     		        echo "deleted!"
     		  else
     		  	echo "note named $@ not found in this project, check visible notes with '$package -l'"
     		    exit 1
     		fi
     	  else #file not found in this project
     	  	if [ -f $mypath/$workdir/$@ ]
     	  	then #ACT WITHOUT ASKING
     		        rm $mypath/$workdir/"$@"
     		        #shift
     		        echo "deleted!"
     		else
     		  	echo "note named $@ not found in this project, check available notes with '$package -l'"
     		fi
           fi
           break
      ;;
    --settings) #launch editor on local settings panel
      #usage: notes --settings --> launch selected editor program (vim/nano) on ~/.notes.conf
      shift
      $myeditor $CONFIG
      break
      ;;
    -p | --print) #dump contents of note straight to stdout (useful if you've set default notes command to 'less/more/tail' or another buffer)
      #usage: notes -p notes_on_tcpdump --> stdout contents of note.
      #FEATURE IMPLEMENTED
      shift
      if [ ! $workdir ]
        then
      	  cat $mypath/"$@"
        else
      	  cat $mypath/$workdir/"$@"
      fi
      break
      ;;
    -v | --version) #print version info
      shift
      echo "notes release: $notes_version"
      break
      ;;
    *)
    if test $# -gt 0; 
      then #evaluate the note name with the reader by default when called
        if [ ! $workdir ] #if at default, open the specified file called:
    	  then
            $myreader $mypath/"$@"
            break
          else
            $myreader $mypath/$workdir/"$@"
            break
        fi
      else
        echo "try notes example or 'notes -h'"
        break
    fi
      ;;
  esac
done
exit 0
