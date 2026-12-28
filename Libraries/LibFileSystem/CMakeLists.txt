set(SOURCES
   FileSystem.cpp
)

webroxi_lib(LibFileSystem filesystem)
target_link_libraries(LibFileSystem PRIVATE LibCore)
