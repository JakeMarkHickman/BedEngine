#!/bin/bash

#TODO: this will need to be a build tool in editor

#Build Path
buildPath="build"                           # The path to build to
StaticBuild=true
Debug=true
Optimise=true

if $Optimise; then
    echo Running Optimisation build...
    OptimiseFlags="-O2"
else
    echo Running Unoptimised build...
    OptimiseFlags="-O0 -g"
fi

SharedDependencies="-IPillowMath/include -ISleepTraceDebugger/Source -IFrameUtility/Source"

#TODO: THIS IS THE RENDER ENGINE LIB BUILD
Dependencies="QuiltRenderEngine/Dependencies"
GLFW="-IBedEngine/Dependencies/GLFW/include"

Source="QuiltRenderEngine/Source"

Includes="$SharedDependencies -I$Source $GLFW -I$Dependencies/stb_image -I$Dependencies/GLEW/include"

OpenGL="$Source/OpenGl"
Cpps="$Source/Duvet.cpp $Source/Shader.cpp $Source/Batch.cpp $Source/GPUBuffer.cpp $Source/VertexArray.cpp $Source/Mesh.cpp $Source/Texture.cpp $Source/Camera.cpp $Dependencies/stb_image/stb_image.cpp $Source/BasicShapes.cpp $Source/OBJLoader.cpp $Source/RenderableObject.cpp" #$OpenGL/OpenGPUBuffer.cpp $OpenGL/OpenShader.cpp $OpenGL/OpenRenderer.cpp  $OpenGL/OpenVertexArray.cpp
Flags="-std=c++20 -Wno-c++20-extensions $OptimiseFlags"
Predef="-DGLEW_STATIC"
OutputFile=""

if $StaticBuild; then
    echo Renderer Building Static
    mkdir -p "$buildPath/Static/renderer/obj"

    RendererbuildPath="$buildPath/Static/renderer"
    OutputFile="Quilt.lib"
    Libs=""
    Flags="$Flags -c"

    for cpp in $Cpps; do
        objname=$(basename "$cpp" .cpp).o
        clang++ $Includes $Libs $Flags $Predef "$cpp" -o "$RendererbuildPath/obj/$objname"
    done

    llvm-ar rcs "$buildPath/Static/$OutputFile" "$RendererbuildPath/obj/"*.o
fi


#TODO: THIS IS THE PHYSICS ENGINE LIB BUILD
Dependencies="MattressPhysicsEngine/Dependencies"
Source="MattressPhysicsEngine/Source"

Includes="$SharedDependencies -I$Source"
Cpps="$Source/TuftingWorld.cpp $Source/PhysicsIntergration.cpp $Source/Collision/CollisionCheck.cpp"
Flags="-std=c++20 -Wno-c++20-extensions $OptimiseFlags"
Predef=""
OutputFile=""

if $StaticBuild; then
    echo Physics Building Static
    mkdir -p "$buildPath/Static/physics/obj"

    PhysicsbuildPath="$buildPath/Static/physics"
    OutputFile="Mattress.lib"
    Libs=""
    Flags="$Flags -c"

    for cpp in $Cpps; do
        objname=$(basename "$cpp" .cpp).o
        clang++ $Includes $Libs $Flags $Predef "$cpp" -o "$PhysicsbuildPath/obj/$objname"
    done

    llvm-ar rcs "$buildPath/Static/$OutputFile" "$PhysicsbuildPath/obj/"*.o
fi


#TODO: THIS IS THE GAME ENGINE AND GAME
#Locations
Dependencies="BedEngine/Dependencies"
Source="BedEngine/Source"
    Bed="$Source/Bed"
        App="$Bed/App"
        Game="$Bed/Game"
        Math="$Bed/Math"
        Tools="$Bed/Tools"
    Graphics="$Source/Graphics"
    Inclusions="$Source/Inclusions"
    Platforms="$Source/Platforms"

#Output
GameOutputFile="Playground"                     # No extention as we will set it after we know what OS we are building for
EngineOutputFile=""                # The engine will always be a dynamic lib

#Includes
sharedIncludes="$SharedDependencies -I$Source -I$Inclusions -I$Dependencies/nlohmann -I$Dependencies/GLFW/include -I$Dependencies/MetaStuff/include -I$Dependencies/stb_image -IMattressPhysicsEngine/Source -IQuiltRenderEngine/Source -IQuiltRenderEngine/Dependencies/GLEW/include"
GameIncludes="$sharedIncludes"
EngineIncludes="$sharedIncludes"

#Libarys
GameLibs=""             # Libs for the game
EngineLibs="$buildPath/Static/Mattress.lib $buildPath/Static/Quilt.lib"             # Libs for the engine

#flags
GameFlags="-fuse-ld=lld-link -std=c++20 -Wno-c++20-extensions $OptimiseFlags"       # Flags for the game
EngineFlags="-fuse-ld=lld-link -std=c++20 -Wno-c++20-extensions $OptimiseFlags"     # Flags for the engine

#Preprocessor Definitions
GamePredef=""                                                                       # Definitions for the game
EnginePredef=""                                                                     # Definitions for the engine

if $Debug; then
    GamePredef="$GamePredef -DBED_DEBUG"
    EnginePredef="$EnginePredef -DBED_DEBUG"
fi

#CPPs
ToolsCpp="$Tools/FileLoader.cpp $Tools/StringSearcher.cpp $Tools/Memory/MemoryPool.cpp $Dependencies/stb_image/stb_image.cpp"

GameObjectsCpp="$Game/Game.cpp $Game/GameObjects/Physics/Collision/Collision.cpp"

EcsCpps="$Bed/ECS/ECS.cpp $Bed/ECS/ComponentManager.cpp $Bed/ECS/EntityManager.cpp $Bed/ECS/World.cpp"

PlatformSpecficCpps=""

EngineCpp="$App/Application.cpp
            $App/Time.cpp
            $ToolsCpp 
            $GameObjectsCpp
            $EcsCpps"

GameCpp="Playground/Source/App.cpp"

#Check what system is being used
if [[ "$uname" == "Linux" ]]; then           # This checks if the version is Linux
    echo Linux is currently unsupported

    PlatformSpecficCpps=""

    # Set Variables
    GamePredef="$GamePredef -DBED_LINUX_PLATFORM"
    EnginePredef="$EnginePredef -DBED_LINUX_PLATFORM"
    outputFile="$outputFile.elf"

elif [[ "$uname" == "Darwin" ]]; then

    echo Mac is currently unsupported

    PlatformSpecficCpps=""

    # Set Variables
    GamePredef="$GamePredef -DBED_MAC_PLATFORM"
    EnginePredef="$EnginePredef -DBED_MAC_PLATFORM"
    GameOutputFile="$GameOutputFile.app"

else

    echo Building for Windows...

    PlatformSpecficCpps=$Platforms/Windows/GLFWWindow.cpp

    # Set Variables
    EngineLibs="$EngineLibs BedEngine/Dependencies/GLFW/glfw3_mt.lib -lopengl32 -luser32 -lkernel32 -lgdi32 -lwinmm -lshell32 -lQuiltRenderEngine/Dependencies/GLEW/lib/Release/x64/glew32s.lib"
    GamePredef="$GamePredef -DBED_WINDOWS_PLATFORM"

    GameFlags="$GameFlags -Wl,/subsystem:console"
    
    EnginePredef="$EnginePredef -DBED_WINDOWS_PLATFORM -DGLEW_STATIC -DGLFW_STATIC"
    GameOutputFile="$GameOutputFile.exe"

fi

# Build the Engine
if $StaticBuild; then
    echo Building Static
    mkdir -p "$buildPath/Static/obj"

    buildPath="$buildPath/Static"

    GameLibs="-DGLFW_STATIC $EngineLibs"
    GamePredef="$EnginePredef"

    EngineLibs=""
    EnginePredef="$EnginePredef"
    EngineOutputFile="BedEngine.lib"
    EngineFlags="$EngineFlags -c"

    for cpp in $EngineCpp $PlatformSpecficCpps; do
        objname=$(basename "$cpp" .cpp).o
        clang++ $EngineIncludes $EngineLibs $EngineFlags $EnginePredef "$cpp" -o "$buildPath/obj/$objname"
    done

    llvm-ar rcs "$buildPath/$EngineOutputFile" "$buildPath/obj/"*.o
else
    echo Building Dynamic
    mkdir -p "$buildPath/Dynamic"

    buildPath="$buildPath/Dynamic"

    EngineLibs="$EngineLibs $buildPath/Mattress.lib"
    EnginePredef="$EnginePredef -DBED_BUILD_DLL -DENGINE_DLL"
    GamePredef="$GamePredef -DENGINE_DLL"
    EngineOutputFile="BedEngine.dll"
    EngineFlags="$EngineFlags -shared"

    clang++ $EngineIncludes $EngineLibs $EngineFlags $EnginePredef -o"$buildPath/$EngineOutputFile" $EngineCpp $PlatformSpecficCpps
fi

GameLibs="$GameLibs $buildPath/BedEngine.lib"

# Build the Game
echo Building Game...
clang++ $GameIncludes $GameLibs $GameFlags $GamePredef -o"$buildPath/$GameOutputFile" $GameCpp