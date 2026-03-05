# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "Debug")
  file(REMOVE_RECURSE
  "CMakeFiles/appsess_3_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/appsess_3_autogen.dir/ParseCache.txt"
  "Positioners/CMakeFiles/appPositioners_autogen.dir/AutogenUsed.txt"
  "Positioners/CMakeFiles/appPositioners_autogen.dir/ParseCache.txt"
  "Positioners/appPositioners_autogen"
  "appsess_3_autogen"
  "controls/CMakeFiles/appcontrols_autogen.dir/AutogenUsed.txt"
  "controls/CMakeFiles/appcontrols_autogen.dir/ParseCache.txt"
  "controls/appcontrols_autogen"
  "signals/CMakeFiles/appsignals_autogen.dir/AutogenUsed.txt"
  "signals/CMakeFiles/appsignals_autogen.dir/ParseCache.txt"
  "signals/appsignals_autogen"
  )
endif()
