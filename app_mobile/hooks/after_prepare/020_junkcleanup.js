#!/usr/bin/env node

var fs = require('fs');
var path = require('path');

var rootDir = process.argv[2];
var platformPath = path.join(rootDir, 'platforms');
var platform = process.env.CORDOVA_PLATFORMS;
var cliCommand = process.env.CORDOVA_CMDLINE;

// hook configuration
//var isRelease = true; // by default this hook is always enabled, see the line below on how to execute it only for release
var isRelease = (cliCommand.indexOf('--release') > -1);
var recursiveFolderSearch = true; // set this to false to manually indicate the folders to process
var foldersToProcess = [ // add other www folders in here if needed (ex. js/controllers)
    'css', 'js', 'lib'
];

var keptPatterns = [ // add filename regex patterns to exclude some files
  /\/www\/templates\/.*/,
  /\/www\/lib\/.*(ionic\/fonts).*/,
  /compiled_app\.css/,
  /compiled_app\.js/,
  /compiled_libs\.js/
]

//if (!isRelease) {
//    return;
//}

switch (platform) {
    case 'android':
        platformPath = path.join(platformPath, platform, 'assets', 'www');
        break;
    case 'ios':
        platformPath = path.join(platformPath, platform, 'www');
        break;
    default:
        console.log('this hook only supports android and ios currently');
        return;
}

foldersToProcess.forEach(function(folder) {
    processFiles(path.join(platformPath, folder));
});

function processFiles(dir) {
    fs.readdir(dir, function (err, list) {
        if (err) {
            console.log('processFiles err: ' + err);
            return;
        }
        list.forEach(function(file) {
            file = path.join(dir, file);
            fs.stat(file, function(err, stat) {
                if (stat.isDirectory()) {
                    if (recursiveFolderSearch ) {
                        processFiles(file);
                    }
                } else {
                    cleanFile(file);
                }
            });
        });
    });
}

function cleanFile(file) {
    var isJunk = true;
    var i; 
    var len = keptPatterns.length;
    for (i = 0; i < len; i++) {
        if (keptPatterns[i].test(file)) {
            isJunk = false;
            break;
        }
    }

    if (isJunk) {
        fs.unlink(file, function (error) {
            console.log("Removed file " + file);
        });
    }
}