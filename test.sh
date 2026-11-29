#!/bin/bash
# function wrap testing for a notes local build

CONFIG=./testing.conf #define conf in local directory ( would point to ~/.notes.conf upstream )
#source it:
. ./testing.conf #the conf file that is auto-generated with definitions
package=test.sh #force call it test.sh to avoid conflicting names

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


###===============LOGICAL CASE/CALL HANDLER===================###

# run script
while test $# -gt 0; do #general while loop to lock behavior surrounding case options. 
  case "$1" in
    -h|--help)
      shift
      echo "help would be called here"
      ;;
    -i|--interactive)
    	shift
    	MAIN_MENU ##launch point? - sub-menus called from there?
      ;;
    -g|--grep) #cat's inexact match + 2 following lines on context. uses -w flag to ensure word match to escape partial-string match.
      #usage: notes -g "<string>" --> pulls matching phrase + 2 appended lines from existing notes + lists note name
      shift
      if test $# -gt 0; then
        #cat $mypath/* | grep -i -A 2 "$@"
        grep -i -A 2 -w "$@" $mypath/* | cut -c $pathlength-
      else
        echo "no match found, try again with quotes or adjust query (or try -k with search parameters)"
        exit 1
      fi
      shift
      ;;
    -n|--new) #create new note or edit existing note (*if specify exact note name)
       #usage: notes -n new_note_<date> --> creates a new file and opens it with selected editor (vim/nano)
      shift
      if test $# -gt 0; then
        $myeditor $mypath/"$@""$notes_extension"
      else
        echo "need to specify a new/existing file name"
      fi
      shift
      ;;
    -e|--edit) #edit existing note
       #usage: notes -e tcpdump_examples --> opens editor selection (vim/nano) on existing file.
      shift
      if test $# -gt 0; then
        $myeditor $mypath/"$@"
      else
        echo "need to specify an existing filename"  
      fi
      break
      ;;
    -l|--list) #list all note names for reference (useful when you've created new notes and haven't refreshed session for tab-complete)
       #usage: notes -l --> list all notes
       ##TODO - fix this function - LS at $mypath/$2 works but the if logic does not.
       #if a folder name is specified - list files in that dir - use color and group directories at the top
       if [ ! $workdir ];
       then
         ls --color --group-directories-first $mypath/$2 #NEW!
       else
       	ls --color --group-directories-first $mypath/$workdir
       fi

        break
      ;;
    -lf|-ld|--list-folders|--list-directories) ## NEW
    	# usage notes -lf <folder-name> --> list notes in folder
    	#ls -d --color ./local-notes/*/
    	ls -d --color $mypath/*/
    	break
      ;;
    --project) #workdir defined
    	#usage notes - define which project you want to work in, if folder doesn't exist, prompt to create one
    	if test $# -gt 0; then
    	  if [ ! -d $mypath/$2 ];
    	  then
    		echo "project $2 not found, create it? (Y/n)"
    		read option
    		case $option in
    			y|Y) 
    			echo "new project created, changing workdir to new project"
    			mkdir $mypath/${2}
    			workdir="$2"
    			break
    			;;
    			n|N) 
    			echo "project not created, exiting"
    			break
    			;;
    			*) 
    			echo "non Y/N response returned, exiting"
    			break
    			;;
    		esac
    	  else #project is found
    		workdir="$2" ## TODO: persist this in the config file?
    		echo "changed workdir to $workdir"
    		break
    	  fi
    	else echo "project name not specified"
    		break
    	fi

      ;;
    -k|--search) #search for string and provide note name of notes that match string for review (man search functionality)
        #usage: notes -k tcpdump --> list notes that include keyword IN the note contents, not just note-name
        shift
        if test $# -gt 0; then
          grep -i -l "$@" $mypath/* | cut -c $pathlength-
        else
          echo "no match found, try again with quotes or adjust query"
        fi
        break
        ;;
    -d|--delete) #delete and ask
      #usage: notes -d <notename> --> delete file but ask for confirmation before execution of rm.
      shift
        echo "delete '$@'? (y/n)"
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
      ;;
    -d!|--delete!) #delete without asking
     #usage: notes -d! <notename> --> immediate deletion of file selected at path if found.
     shift
        rm $mypath/"$@"
      shift
     ;;
    -p | --print | print) #dump contents of note straight to stdout (useful if you've set default notes command to 'less/more/tail' or another buffer)
      #usage: notes -p notes_on_tcpdump --> stdout contents of note.
      shift
      if test $# -gt 0; then
        cat $mypath/"$@" #edit this later to include a variable option for actually PRINTING the file
        break
      fi
      ;;
    *)
   if test $# -gt 0; then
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
