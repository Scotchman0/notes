#!/bin/bash
# function wrap testing for a notes local build

RELEASE=v6.0.1


CONFIG=./testing.conf #define conf in local directory ( would point to ~/.notes.conf upstream )
#source it:
. ./testing.conf #the conf file that is auto-generated with definitions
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


first_run() {
# generate initial conf file + default values for editing later (but will still work if user cancels script at this point)
touch $update_config
mkdir ./local-notes
update_config
}


update_config() {
cat <<'EOF' > $CONFIG
# Notes configuration file (can be edited directly or with `notes --settings`)
# changing the below values will modify the 'notes' command behavior

#---------VARIABLE DEFINITIONS--------

# Default Directory for Notes storage (leave out trailing slash on target dir):
mypath=~/my-notes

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
#------Do Not Modify These Lines-----
EOF

#inject current version into the release: (e.g. patch versus install)
if [ -z $notes_version ] 
  then
  echo notes_version=$RELEASE >> $CONFIG
fi
  
# placing this inside the first_run function means it shouldn't check for the note: 'example' every time we fire
# but also if the example note exists, we shouldn't touch it - this function might be called again on patch update day
  EXAMPLE_NOTE=~/my-notes/example
if [ ! -f "$EXAMPLE_NOTE" ]; then
   example_note_gen
   echo "created an initial setup note in ~/my-notes/example"
fi
}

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
    	#FEATURE DONE
      shift
      echo "help would be called here"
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
       	 ls --color --group-directories-first $mypath/$workdir
       fi
        break
      ;;
    -lf|-ld|--list-folders|--list-directories) ## Acquire folder names for navigation:
    	# usage notes -lf <folder-name> --> list notes in folder
    	#FEATURE IMPLEMENTED
    	echo "Top level project directory: (default) at $mypath - project spaces:"
    	echo "NAME:"
    	for i in $(ls -d --color $mypath/*/); do echo $i | awk -F '/' {'print $3'}; done
    	break
      ;;
    --project) #workdir defined
    	#FEATURE IMPLEMENTED
    	# define which project you want to work in, if folder doesn't exist, prompt to create one
    	# if project name is left blank, report where we are, if project name is 'default' return to top-level
    	# if project name is specified, move into it
    	# evaluate if a project name is specified:
    	if [ ! -z "$2" ] #if arg is NOT null (arg is sent)
    	then
    		if [ "$2" == "default" ] #evaluate if the project name is default
    		  then #if it is 'default'
    		  	echo "setting project to default (top level directory) at $mypath"
    		  	workdir=""
    		  	# set the persistent workdir in the .conf file for persistent project handling (here return to null):
    		  	sed -i "/^workdir=/c\workdir=$workdir" $CONFIG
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
    	if [ -f $mypath/$2 ] #confirm find the file
    	  then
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
    				;;
    			esac
    		else #target dir not found
    			echo "target project $3 not found - verify spelling of project name"
    			break
    		fi
    	else #file name not found
    		echo "note name $2 not found - you are currently in project $mypath/$workdir - check path and spelling"
    		break 
    	fi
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
    if test $# -gt 0; then #evaluate the note name with the reader by default when called
      $myreader $mypath/"$@"
      break
     else
      echo "try notes example or 'notes -h'"
      break
    fi
      ;;
  esac
done
exit 0
