var gulp = require('gulp');
var gutil = require('gulp-util');
var bower = require('bower');
var concat = require('gulp-concat');
var sass = require('gulp-sass');
var minifyCss = require('gulp-minify-css');
var rename = require('gulp-rename');
var sh = require('shelljs');
//var preprocess = require('gulp-preprocess');
var coffee = require('gulp-coffee');
var notify = require('gulp-notify');
var argv = require('yargs').argv;
var os = require('os');
var replace = require('gulp-replace');
//var watch = require('gulp-watch');
var usemin = require('gulp-usemin');
var googleTTS = require('google-tts-api');

var paths = {
  sass: ['./scss/**/*.scss'],
  coffee: ['./coffee_scripts/**/*.js.coffee', './coffee_scripts/shared/**/*.js.coffee']
};

gulp.task('serve:before', ['compile_js_css','watch']);

gulp.task('default', ['sass']);

gulp.task('sass', function(done) {
  gulp.src('./scss/ionic.app.scss')
    .pipe(sass())
    .on('error', sass.logError)
    .pipe(gulp.dest('./www/css/'))
    .pipe(minifyCss({
      keepSpecialComments: 0
    }))
    .pipe(rename({ extname: '.min.css' }))
    .pipe(gulp.dest('./www/css/'))
    .on('end', done);
});

gulp.task('coffee',function(done){
  var stream = gulp.src(paths.coffee);
  var coffee_stream = coffee({bare: true}).on('error', function(error){
    gutil.log(error);
    stream.pipe(notify({message: "Coffee Error!", onLast: true}));
    coffee_stream.end()
  });
  stream.pipe(coffee_stream)
  .pipe(concat('compiled_coffee_scripts.js'))
  .pipe(gulp.dest('./www/js/'))
  .on('end', done);
});

gulp.task('compile_js_css', ['sass', 'coffee'], function(){
    
  return gulp.src('./www/templates/compile_js_css.html')
    .pipe(usemin({
      css: [ ],
      html: [ ],
      js: [ ],
      inlinejs: [ ],
      inlinecss: [  ]
    }))
    .pipe(gulp.dest('./www/'));
})


gulp.task('watch', function() {
  gulp.watch(paths.sass, ['compile_js_css']);
  gulp.watch(paths.coffee, ['compile_js_css']);
  //gulp.watch(paths.sass, function(event){
  //  gulp.start('sass');
  //});
  //gulp.watch(paths.coffee, function(event){
  //  gulp.start('coffee');
  //});
});

gulp.task('install', ['git-check'], function() {
  return bower.commands.install()
    .on('log', function(data) {
      gutil.log('bower', gutil.colors.cyan(data.id), data.message);
    });
});

gulp.task('git-check', function(done) {
  if (!sh.which('git')) {
    console.log(
      '  ' + gutil.colors.red('Git is not installed.'),
      '\n  Git, the version control system, is required to download Ionic.',
      '\n  Download git here:', gutil.colors.cyan('http://git-scm.com/downloads') + '.',
      '\n  Once git is installed, run \'' + gutil.colors.cyan('gulp install') + '\' again.'
    );
    process.exit(1);
  }
  done();
});

gulp.task('config', function() {
  config_app(argv.e || "development")  
});

gulp.task('config_production', function(){
  config_app('production')
})

gulp.task('config_development', function(){
  config_app('development')
})

gulp.task('config_run', function(){
  config_app('run')
})

gulp.task('find_lan_ip_address', function(){
  
  console.log(find_lan_ip_address());
  
})

gulp.task('google_tts', function(){
  text = argv.t
  googleTTS(text, 'en', 1)   // speed normal = 1 (default), slow = 0.24 
  .then(function (url) {
    console.log(url); // https://translate.google.com/translate_tts?... 
  })
  .catch(function (err) {
    console.error(err.stack);
  });  
})

var config_app = function(env){
  
  if (env != 'development' && env != 'production' && env != 'run') {
    throw("Invalid environment: " + env);
  }
  
  gulp.src('./ionic.config.' + env + '.json')
      .pipe(concat('ionic.config.json'))
      .pipe(gulp.dest('./'));
  
  file_name = 'constants.' + env + '.coffee';
  
  folder = './coffee_scripts/ah_constants/';
  
  gulp.src(folder + file_name)
      .pipe(replace(/\{lan_ip_address\}/g, find_lan_ip_address() ))
      .pipe(concat('constants.js.coffee'))
      .pipe(gulp.dest(folder));    
}

var find_lan_ip_address = function(){
  
  var lan_address = '';
  
  var interfaces = os.networkInterfaces();
  
  for (var k in interfaces) {
      for (var k2 in interfaces[k]) {
          var address = interfaces[k][k2];
          if (address.family === 'IPv4' && !address.internal && /^192\.168\.(0|1)/.test(address.address)) {
              lan_address = address.address;
          }
      }
  }
  
  return lan_address;
  
}
