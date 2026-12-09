import SpriteKit
import GameplayKit
import AVFoundation
import AVFoundation







struct PhysicsCategory {
    static let Player: UInt32 = 0x1 << 0
    static let Ground: UInt32 = 0x1 << 1
    static let Obstacle: UInt32 = 0x1 << 2
    static let Police: UInt32 = 0x1 << 3
    static let Coin: UInt32 = 0x1 << 4
    static let player2: UInt32 = 0x1 << 5
    

}

class Cutscene: SKScene {
    var cutsceneAudioPlayer: AVAudioPlayer?
    var cutsceneFrames: [SKTexture] = []
    var currentFrameIndex = 0
    var cutsceneSoundAction: SKAction?
    var cutsceneSound: SKAction?
    var cutsceneSoundPlayer: SKAudioNode?
    var isCutsceneSkipped = false
    static var cutsceneSkipped: Bool = false // To keep track of whether the
    var backgroundMusicPlayer: AVAudioPlayer? // تعريف متغير الموسيقى الخلفية
    var cutsceneSoundPlayere: AVAudioPlayer? // تعريف المتغير الخاص بالصوت
    var backgroundMusicPlayere: AVAudioPlayer? // تعريف المتغير الخاص بالموسيقى الخلفية
    
    //cutscene was skipped
    
  

    
    
    override func didMove(to view: SKView) {
        loadCutsceneFrames()
        showCutscene()
        
    }
    
    func loadCutsceneFrames() {
        // Load all 58 frames into the cutsceneFrames array
        for i in 1...58 {
            let frameName = String(format: "ezgif-frame-%03d", i)
            let texture = SKTexture(imageNamed: frameName)
            cutsceneFrames.append(texture)
        }
    }
    
    func showCutscene() {
            if !cutsceneFrames.isEmpty {
                let cutsceneSprite = SKSpriteNode(texture: cutsceneFrames[currentFrameIndex])
                cutsceneSprite.position = CGPoint(x: frame.midX, y: frame.midY)
                cutsceneSprite.size = self.size
                cutsceneSprite.zPosition = 1
                self.addChild(cutsceneSprite)
                
                // Play sound using AVAudioPlayer
                if let soundPath = Bundle.main.path(forResource: "typing", ofType: "mp3") {
                    let soundURL = URL(fileURLWithPath: soundPath)
                    do {
                        cutsceneAudioPlayer = try AVAudioPlayer(contentsOf: soundURL)
                        cutsceneAudioPlayer?.play()
                    } catch {
                        print("Error loading audio file")
                    }
                }
                
                let frameDuration = 20.0 / Double(cutsceneFrames.count) // مدة كل إطار
                let waitAction = SKAction.wait(forDuration: frameDuration)
                let changeFrameAction = SKAction.run {
                    if self.currentFrameIndex < self.cutsceneFrames.count - 1 {
                        self.currentFrameIndex += 1
                        cutsceneSprite.texture = self.cutsceneFrames[self.currentFrameIndex]
                    } else {
                        self.goToLoadingPage()
                    }
                }
                let sequenceAction = SKAction.sequence([waitAction, changeFrameAction])
                let repeatAction = SKAction.repeat(sequenceAction, count: cutsceneFrames.count)
                
                cutsceneSprite.run(repeatAction)
                
                // Create a text label to act as a button
                let skipLabel = SKLabelNode(text: "تخطي")
                skipLabel.fontName = "Paxalah"
                skipLabel.fontSize = 20
                skipLabel.fontColor = .white
                skipLabel.position = CGPoint(x: self.frame.midX * 1.8, y: self.frame.minY + (self.frame.height * 0.1)) // نسبة من العرض والارتفاع
                skipLabel.name = "تخطي" // Set a name to identify it
                skipLabel.zPosition = 3
                self.addChild(skipLabel)
                
                // Add touch handling for the skip button
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
                self.view?.addGestureRecognizer(tapGesture)
            }
        }
        @objc func handleTap(_ sender: UITapGestureRecognizer) {
            let location = sender.location(in: self.view)
            let touchLocation = convertPoint(fromView: location)
            
            if let node = atPoint(touchLocation) as? SKLabelNode, node.name == "تخطي" {
                // Stop the cutscene audio
                cutsceneAudioPlayer?.stop()
                
                // Skip the cutscene
                goToLoadingPage()
            }
        }
  
    
    func goToLoadingPage() {
        // Stop the cutscene sound
        self.removeAction(forKey: "cutsceneSound")
        
        // Transition to the loading page
        let mainMenuScene = MainMenuScene(size: self.size)
        let transition = SKTransition.fade(withDuration: 1.0)
        self.view?.presentScene(mainMenuScene, transition: transition)
    }
}
class MainMenuScene: SKScene {
    
    var instructionsLabel: SKLabelNode! // تعريف متغير للإشارة إلى التسمية
    var backButton: SKSpriteNode! // تعريف متغير للإشارة إلى زر الرجوع
    var stbNode: SKSpriteNode? // تعريف متغير للإشارة إلى شاشة "stb"
    var musButton: SKSpriteNode!
    var soundButton: SKSpriteNode! // متغير جديد لزر الصوت
    var settingsAreVisible = false
    var musIsOn = true
    var soundIsOn = true // علم لتتبع حالة زر الصوت
    var ButtonSound: SKAction!
    var infoButton: SKSpriteNode!
    var infoScreenIsVisible = false
    var infoNode: SKSpriteNode?
    
    
    var isInteractionEnabled: Bool = true
    let backgroundmusic = SKAudioNode(fileNamed: "sound")
    
    
    var backgroundMusicPlayer: AVAudioPlayer?
    var soundEffectsPlayer: AVAudioPlayer?
    
    let loadingImageNames = ["loadingImage1", "loadingImage2", "loadingImage3", "loadingImage4", "loadingImage5", "loadingImage6"]
    static var nomusic: Bool = false
    static var nosound: Bool = false
    
    
    override func didMove(to view: SKView) {
        // Stop any ongoing sounds from the previous scene
        self.removeAction(forKey: "cutsceneSound")
        
        // Check if the cutscene has been skipped or played before
        if !Cutscene.cutsceneSkipped {
            // Show the cutscene
            showCutscene()
        } else {
            // Show the loading page directly if the cutscene was skipped
            showLoadingPage()
        }
        
        // Additional setup for MainMenuScene (if needed)
        setupMainMenu()
    }
    
    func setupMainMenu() {
        // Play sound or perform other setup tasks
        let soundAction = SKAction.playSoundFileNamed("mainMenuSound", waitForCompletion: false)
        self.run(soundAction, withKey: "mainMenuSound")
        
        // Additional setup code for MainMenuScene
    }
    
    
    func showCutscene() {
        let cutscene = Cutscene(size: self.size)
        Cutscene.cutsceneSkipped = true // Ensure the cutscene is skipped for future sessions
        let transition = SKTransition.fade(withDuration: 1.0)
        self.view?.presentScene(cutscene, transition: transition)
    }
    
    
    func showLoadingPage() {
        for (index, imageName) in loadingImageNames.enumerated() {
            let loadingImage = SKSpriteNode(imageNamed: imageName)
            loadingImage.position = CGPoint(x: frame.midX, y: frame.midY)
            loadingImage.zPosition = 100
            loadingImage.size = self.size
            loadingImage.alpha = 0 // البداية تكون الصورة مخفية
            self.addChild(loadingImage)
            
            // حساب وقت الانتظار بناءً على الترتيب لتظهر الصور بشكل متسلسل
            let fadeInAction = SKAction.fadeIn(withDuration: 0.5)
            let waitAction = SKAction.wait(forDuration: 0.5 * Double(index)) // يظهر كل صورة بعد فترة انتظار
            let fadeOutAction = SKAction.fadeOut(withDuration: 0.5)
            let sequence = SKAction.sequence([waitAction, fadeInAction, SKAction.wait(forDuration: 0.5), fadeOutAction])
            loadingImage.run(sequence)
        }
        
        // إزالة شاشة التحميل بعد انتهاء عرض جميع الصور
        let totalDuration = 0.5 * Double(loadingImageNames.count) + 0.5 // الحساب الإجمالي للوقت
        let waitAction = SKAction.wait(forDuration: totalDuration)
        let removeLoadingPageAction = SKAction.run {
            self.removeLoadingPage()
        }
        self.run(SKAction.sequence([waitAction, removeLoadingPageAction]))
    }
    
    func removeLoadingPage() {
        self.removeAllChildren() // إزالة جميع العناصر من المشهد
        setupUI() // إعداد شاشة البداية بعد إزالة شاشة التحميل
        setupAudio()
        if MainMenuScene.nomusic == true {
            backgroundMusicPlayer?.pause()
            
        }
        
    }
    
    
    func setupAudio() {
        // إعداد الموسيقى الخلفية
        if let musicURL = Bundle.main.url(forResource: "sound", withExtension: "mp3") {
            do {
                backgroundMusicPlayer = try AVAudioPlayer(contentsOf: musicURL)
                backgroundMusicPlayer?.numberOfLoops = -1 // تشغيل الموسيقى بشكل مستمر
                backgroundMusicPlayer?.prepareToPlay()
                backgroundMusicPlayer?.play()
                print("Background music started")
            } catch {
                print("Error loading background music")
            }
        }
        
    }
    
    
    func setupUI() {
        // Background
        let background = SKSpriteNode(imageNamed: "startBackground")
        background.position = CGPoint(x: frame.midX, y: frame.midY)
        background.size = self.size
        background.zPosition = -1
        addChild(background)
        
        let title = SKSpriteNode(imageNamed: "هجت")
        title.position = CGPoint(x: frame.midX - 225 , y: frame.midY + 50)
        title.name = "هجت"
        addChild(title)
        
        // Start Button
        let startButton = SKSpriteNode(imageNamed: "startButton")
        startButton.position = CGPoint(x: frame.midX - 225 , y: frame.midY - 50)
        startButton.name = "startButton"
        addChild(startButton)
        
        // Setting Button
        let settingButton = SKSpriteNode(imageNamed: "stting")
        settingButton.position = CGPoint(x: self.frame.minX + settingButton.size.width + 10, y: self.frame.maxY - 50)
        settingButton.name = "stting"
        addChild(settingButton)
        
        // sos Button
        let sos = SKSpriteNode(imageNamed: "sos")
        sos.setScale(0.19)
        sos.name = "sos"
        let padding: CGFloat = 5.0 // المسافة من الحافة
        sos.position = CGPoint(x: self.frame.minX + sos.size.width / 0.59 + padding,
                               y: self.frame.maxY - sos.size.height / 2.35 - padding)
        
        addChild(sos)
        
        
        // Back Button
        backButton = SKSpriteNode(imageNamed: "back") // تأكد من أن اسم الصورة هو "back"
        backButton.position = CGPoint(x: self.frame.midX - -266 , y: self.frame.midY - -85)
        backButton.name = "back"
        backButton.zPosition = 5
        backButton.isHidden = true // اخفاء زر الرجوع بشكل افتراضي
        addChild(backButton)
        
        // Instructions
        instructionsLabel = SKLabelNode(text: "ابدأ !") // تخزين التسمية في المتغير
        instructionsLabel.fontName = "Paxalah"
        instructionsLabel.fontSize = 29
        instructionsLabel.fontColor = UIColor.white
        instructionsLabel.position = CGPoint(x: self.frame.midX - 223 , y: self.frame.midY - 55)
        instructionsLabel.zPosition = 2
        addChild(instructionsLabel)
        
        // Mus Button
        if MainMenuScene.nomusic{
            musButton = SKSpriteNode(imageNamed: "musoff")
            
        }
        else{
            musButton = SKSpriteNode(imageNamed: "mus")
        }
        musButton.position = CGPoint(x: self.frame.midX - -20, y: self.frame.midY - -20)
        musButton.size = CGSize(width: 50, height: 50) // حجم جديد للزر
        musButton.name = "musButton"
        musButton.zPosition = 2
        musButton.isHidden = true
        addChild(musButton)
        if MainMenuScene.nosound{
            // Sound Button
            soundButton = SKSpriteNode(imageNamed: "soundoff")
        }
        
        else{
            soundButton = SKSpriteNode(imageNamed: "sound")
            
        }
        soundButton.position = CGPoint(x: self.frame.midX - 150, y: self.frame.midY - -20)
        soundButton.size = CGSize(width: 50, height: 50) // حجم جديد للزر
        soundButton.name = "soundButton"
        soundButton.zPosition = 2
        soundButton.isHidden = true
        addChild(soundButton)
    }
    func setupButtonSound() {
        if MainMenuScene.nosound != true{
            // Load the sound file and create an SKAction
            let ButtonSound = SKAction.playSoundFileNamed("Button.mp3", waitForCompletion: false)
            
            run(ButtonSound)
        }
    }
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
          for touch in touches {
              let location = touch.location(in: self)
              let touchedNodes = nodes(at: location)
              
              if touchedNodes.contains(where: { $0.name == "sos" }) {
                  showInfo()
                  setupButtonSound()
              }
              
              if touchedNodes.contains(where: { $0.name == "back" }) {
                  hideInfoScreen()
                  setupButtonSound()
              }
              
              if touchedNodes.contains(where: { $0.name == "startButton" }) {
                  let gameplayScene = GameScene(size: self.size)
                  let transition = SKTransition.fade(withDuration: 1.0)
                  self.view?.presentScene(gameplayScene, transition: transition)
                  setupButtonSound()
              }
              
              if touchedNodes.contains(where: { $0.name == "stting" }) {
                  showSettings()
                  setupButtonSound()
              }
              if touchedNodes.contains(where: { $0.name == "back" }) {
                  hideSettings()
                  setupButtonSound()
              }
              if touchedNodes.contains(where: { $0.name == "musButton" }) {
                  if MainMenuScene.nomusic == false {
                      musButton.texture = SKTexture(imageNamed: "musoff")
                      backgroundMusicPlayer?.pause()
                      print("Music paused")
                  } else {
                      musButton.texture = SKTexture(imageNamed: "mus")
                      backgroundMusicPlayer?.play()
                      print("Music playing")
                  }
                  MainMenuScene.nomusic.toggle()
                  setupButtonSound()
              }
              
              if touchedNodes.contains(where: { $0.name == "soundButton" }) {
                  if MainMenuScene.nosound == false {
                      soundButton.texture = SKTexture(imageNamed: "soundoff")
                      soundEffectsPlayer?.stop()
                      print("Sound effects stopped")
                  } else {
                      soundButton.texture = SKTexture(imageNamed: "sound")
                      soundEffectsPlayer?.prepareToPlay()
                      print("Sound effects ready to play")
                  }
                  MainMenuScene.nosound.toggle()
                  setupButtonSound()
              }
          }
      }

    func showSettings() {
            if !settingsAreVisible && !infoScreenIsVisible {  // تأكد من عدم عرض الإعدادات إذا كانت المعلومات مفتوحة
                // تعطيل التفاعل مع الأزرار الأخرى عند عرض نافذة الإعدادات
                isInteractionEnabled = false
                updateButtonInteraction()

                instructionsLabel.isHidden = true
                backButton.isHidden = false
                musButton.isHidden = false
                soundButton.isHidden = false

                // إضافة ستايل الإعدادات
                let stbTexture = SKTexture(imageNamed: "stb")
                stbNode = SKSpriteNode(texture: stbTexture)
                stbNode?.size = CGSize(width: self.size.width, height: self.size.height)
                stbNode?.position = CGPoint(x: self.size.width / 2, y: self.size.height / 2)
                stbNode?.zPosition = 1
                stbNode?.name = "stb"

                if let stbNode = stbNode {
                    self.addChild(stbNode)
                }

                // إضافة زر باسم arrqb
                let arrqbTexture = SKTexture(imageNamed: "arrqb")
                let arrqbButton = SKSpriteNode(texture: arrqbTexture)
                arrqbButton.setScale(0.8)
                arrqbButton.position = CGPoint(x: self.size.width / 2, y: self.size.height / 2 - 50)
                arrqbButton.zPosition = 10
                arrqbButton.name = "arrqbButton"

                // إضافة العقد (nodes) إلى المشهد
                self.addChild(arrqbButton)

                settingsAreVisible = true
            }
        }

        
        func hideSettings() {
            if settingsAreVisible {
                // إعادة تفعيل التفاعل مع الأزرار الأخرى
                isInteractionEnabled = true
                updateButtonInteraction()

                instructionsLabel.isHidden = false
                backButton.isHidden = true
                musButton.isHidden = true
                soundButton.isHidden = true

                // إزالة الأصول المتعلقة بالإعدادات
                if let stbNode = self.childNode(withName: "stb") {
                    stbNode.removeFromParent()
                }

                if let arrqbButton = self.childNode(withName: "arrqbButton") {
                    arrqbButton.removeFromParent()
                }

                settingsAreVisible = false
            }
        }
      func showInfo() {
          if !infoScreenIsVisible && !settingsAreVisible {
              isInteractionEnabled = false
              updateButtonInteraction()
              
              let infoTexture = SKTexture(imageNamed: "info")
              infoNode = SKSpriteNode(texture: infoTexture)
              infoNode?.size = CGSize(width: self.size.width, height: self.size.height)
              infoNode?.position = CGPoint(x: self.size.width / 2, y: self.size.height / 2)
              infoNode?.zPosition = 3
              infoNode?.name = "info"
              
              if let infoNode = infoNode {
                  self.addChild(infoNode)
              }
              
              backButton.isHidden = false
              instructionsLabel.isHidden = false
              
              infoScreenIsVisible = true
          }
      }

      func hideInfoScreen() {
          if infoScreenIsVisible {
              isInteractionEnabled = true
              updateButtonInteraction()
              
              if let infoNode = self.childNode(withName: "info") {
                  infoNode.removeFromParent()
              }
              
              backButton.isHidden = true
              instructionsLabel.isHidden = false
              
              infoScreenIsVisible = false
          }
      }

      func updateButtonInteraction() {
          // Implement your logic to update button interactions
      }

      
  }
class GameScene: SKScene, SKPhysicsContactDelegate {
        
        let backgroundmusic = SKAudioNode(fileNamed: "sound")
        let backgroundmusic1 = SKAudioNode(fileNamed: "run")
        
        var isPlayerInTmrMode: Bool = false
        var meterValue: Int = 0
        var meter: SKLabelNode!
        
        var playtmrNode: SKSpriteNode? // Add this property to store the playtmrNode
        
        
        var background1: SKSpriteNode!
        var background2: SKSpriteNode!
        var background3: SKSpriteNode!
        var scrollSpeed: CGFloat = 2.0
        
        var player: SKSpriteNode!
        var playerTextures: [SKTexture] = []
        let jumpImpulse: CGFloat = 60.0
        var isPlayerOnGround = false
        
        var obstacle1: SKSpriteNode!
        var obstacle2: SKSpriteNode!
        
        var police: SKSpriteNode!
        var policeTextures: [SKTexture] = []
        
        var lives: Int = 3 // Player starts with 3 lives
        var coffeeCups: [SKSpriteNode] = []
        
        var coinTextures: [SKTexture] = []
        
        
        
        
        
        var coinGenerationTimer: Timer?
        
        var runningSoundAction: SKAction!
        var jumpSoundAction: SKAction!
        
        var isPlayerInTornado = false
        var jumpPressCount = 0
        
        var hole: SKSpriteNode!
        var cone: SKSpriteNode!
        var tornado: SKSpriteNode!
        var tmr: SKSpriteNode!
        var ball: SKSpriteNode!
        var letter: SKSpriteNode!
        
        var playingresumed: SKLabelNode!
        var exitButton: SKLabelNode!
        
        var pauseButton: SKSpriteNode!
        
        
        var resumeButton: SKSpriteNode!
        
        var lastObstacleTime: TimeInterval = 0
        var startTime: TimeInterval = Date().timeIntervalSinceReferenceDate
        
        var spawntmr = false
        var spawnletter = false
        
        private var elapsedTime: TimeInterval = 0
        private var elapsedTime2: TimeInterval = 0
        private let firstInterval: TimeInterval = 15
        private let secondInterval: TimeInterval = 5
        
        var backgrounds: [SKSpriteNode] = []
        
        
        var obstacleSpeed: CGFloat = 5
        
        // Target values
        let targetScrollSpeed: CGFloat = 12
        let targetObstacleSpeed: CGFloat = 2
        
        // Speed adjustment duration (in seconds)
        let duration: TimeInterval = 60.0
        
        // Set up a timer to gradually adjust the speed values
        let speedAdjustmentInterval: TimeInterval = 0.01
        var elapsedTimee: TimeInterval = 0
        
        
        var letterindex = 0
        var ii = 0
        let letterImages = ["A", "S", "H", "J", "A2", "R"]
        var letterNodes: [SKSpriteNode] = []
        
        
        
        override func didMove(to view: SKView) {
            physicsWorld.contactDelegate = self
            
            // Background setup
            setupBackgrounds()
            
            // Player setup
            setupPlayer()
            
            // Ground setup
            setupGround()
            
            // Obstacles setup
            //        setupObstacles()
            startObstacleGeneration()
            
            
            // Police setup
            setupPolice()
            
            // Coffee Cups (Lives) setup
            setupCoffeeCups()
            
            // Coin setup
            setupCoin()
            
            
            // Meter setup
            setupMeter()
            
            // Start coin generation
            startCoinGeneration()
            if MainMenuScene.nomusic != true {
                addChild(backgroundmusic)
            }
            if MainMenuScene.nosound != true{
                addChild(backgroundmusic1)
            }
            rg()
            
            didSimulatePhysics()
            
            startSpeedAdjustment()
            
            setupASHJARWord()
            
            
            // إضافة زر التوقف (Pause Button)
            pauseButton = SKSpriteNode(imageNamed: "pauseButton")
            pauseButton.setScale(0.5)
            //        pauseButton.position = CGPoint(x: frame.maxX - pauseButton.size.width - 50, y: frame.maxY - pauseButton.size.height - 50)
            
            pauseButton.position = CGPoint(x: frame.maxX - 50, y: frame.maxY - 50)
            pauseButton.zPosition = 10
            pauseButton.name = "pauseButton"
            self.addChild(pauseButton)
            
        }
        
        
        
        override func didSimulatePhysics() {
            super.didSimulatePhysics()
            
            // Check if the player has moved outside the frame
            if let player = self.player {
                if player.position.x < frame.minX || player.position.x > frame.maxX ||
                    player.position.y < frame.minY || player.position.y > frame.maxY {
                    // Call the game over function
                    gameOver()
                    
                }
            }
        }
        
        
        func setupCoinSound() {
            // Load the sound file and create an SKAction
            if MainMenuScene.nosound != true{
                let coinSound = SKAction.playSoundFileNamed("coin.wav", waitForCompletion: false)
                
                // Repeat the sound action continuously
                //        jumpSoundAction = SKAction.repeatForever(jumpSound)
                
                // Play the sound action
                run(coinSound)
            }
        }
        
        
        
        
        
        
        func startSpeedAdjustment() {
            let speedAdjustmentAction = SKAction.repeatForever(SKAction.sequence([
                SKAction.run(adjustSpeed),
                SKAction.wait(forDuration: speedAdjustmentInterval)
            ]))
            run(speedAdjustmentAction)
        }
        
        func adjustSpeed() {
            elapsedTimee += speedAdjustmentInterval
            
            let progress = CGFloat(min(elapsedTimee / duration, 1.0)) // Ensure progress is between 0 and 1
            
            // Linearly interpolate between the start and target values
            scrollSpeed = 3 + (targetScrollSpeed - 3) * progress
            obstacleSpeed = 5 + (targetObstacleSpeed - 5) * progress
            
            // Stop adjusting if we've reached the duration
            if progress >= 1.0 {
                removeAction(forKey: "speedAdjustment")
            }
        }
        
        func setupJumpSound() {
            // Load the sound file and create an SKAction
            if MainMenuScene.nosound != true{
                let jumpSound = SKAction.playSoundFileNamed("jump.mp3", waitForCompletion: false)
                
                // Repeat the sound action continuously
                //        jumpSoundAction = SKAction.repeatForever(jumpSound)
                
                // Play the sound action
                run(jumpSound)
            }
        }
        
        
        func rg(){
            
            let rg = SKSpriteNode(imageNamed: "rg")
            rg.position = CGPoint(x: frame.minX + rg.size.width / 2, y: frame.midY)
            rg.zPosition = -10
            addChild(rg)
            
        }
        
        func setupBackgrounds() {
            let backgroundNames = (1...13).map { "b\($0)" }
            var lastBackground: SKSpriteNode?
            
            for backgroundName in backgroundNames {
                let background = SKSpriteNode(imageNamed: backgroundName)
                
                // Scale the background to fit the screen height and maintain the aspect ratio
                let scale = frame.height / background.size.height
                background.setScale(scale)
                
                // Position the background
                background.position = lastBackground == nil ?
                CGPoint(x: frame.minX + background.size.width / 2, y: frame.midY) :
                CGPoint(x: lastBackground!.position.x + lastBackground!.size.width, y: frame.midY)
                
                background.zPosition = -1
                backgrounds.append(background)
                addChild(background)
                lastBackground = background
            }
        }
        
        
        //    func setupBackgrounds() {
        //
        //
        //        let backgroundNames = (1...15).map { "b\($0)" }
        //        var lastBackground: SKSpriteNode?
        //
        //        for backgroundName in backgroundNames {
        //            let background = SKSpriteNode(imageNamed: backgroundName)
        //            background.position = lastBackground == nil ?
        //            CGPoint(x: frame.minX + background.size.width / 2, y: frame.midY) :
        //            CGPoint(x: lastBackground!.position.x + lastBackground!.size.width, y: frame.midY)
        //            background.zPosition = -1
        //            backgrounds.append(background)
        //            addChild(background)
        //            lastBackground = background
        //        }
        //    }
        
        
        
        func setupPlayer() {
            for i in 1...2 {
                let texture = SKTexture(imageNamed: "playerrr\(i)")
                playerTextures.append(texture)
            }
            
            player = SKSpriteNode(texture: playerTextures[0])
            player.setScale(0.8)
            player.position = CGPoint(x: frame.midX, y: frame.minY + player.size.height / 2)
            player.zPosition = 1
            player.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 60))
            player.physicsBody?.affectedByGravity = true
            player.physicsBody?.allowsRotation = false
            player.physicsBody?.categoryBitMask = PhysicsCategory.Player
            player.physicsBody?.contactTestBitMask = PhysicsCategory.Ground | PhysicsCategory.Obstacle | PhysicsCategory.Police
            player.physicsBody?.collisionBitMask = PhysicsCategory.Ground | PhysicsCategory.Obstacle | PhysicsCategory.Police
            addChild(player)
            
            let animateAction = SKAction.animate(with: playerTextures, timePerFrame: 0.1)
            let repeatAction = SKAction.repeatForever(animateAction)
            player.run(repeatAction)
        }
        
        func setupGround() {
            let ground = SKSpriteNode(color: UIColor.clear, size: CGSize(width: frame.width, height: 50))
            ground.position = CGPoint(x: frame.midX, y: frame.minY + ground.size.height / 2)
            ground.zPosition = 0
            ground.physicsBody = SKPhysicsBody(rectangleOf: ground.size)
            ground.physicsBody?.isDynamic = false
            ground.physicsBody?.categoryBitMask = PhysicsCategory.Ground
            ground.physicsBody?.contactTestBitMask = PhysicsCategory.Player
            ground.physicsBody?.collisionBitMask = PhysicsCategory.Player
            addChild(ground)
        }
        
        func startObstacleGeneration() {
            // Start generating obstacles with a repeating action
            let generateObstacleAction = SKAction.run {
                self.generateRandomObstacle()
            }
            
            // Wait for a random time interval before generating the next obstacle
            let waitAction = SKAction.wait(forDuration: TimeInterval(CGFloat.random(in: 1.5...3.0)))
            
            // Sequence the generate and wait actions
            let sequence = SKAction.sequence([generateObstacleAction, waitAction])
            
            // Repeat this sequence forever
            let repeatAction = SKAction.repeatForever(sequence)
            
            self.run(repeatAction)
        }
        
        //    func generateRandomObstacle() {
        //        // Randomly select the obstacle type (tornado, hole, cone, etc.)
        //        let obstacleType = Int.random(in: 1...3)
        //
        //        switch obstacleType {
        //        case 1:
        //            setupTornado()
        //        case 2:
        //            setupHole()
        //        case 3:
        //            setupCone()
        //        default:
        //            return
        //        }
        //    }
        
        
        
        
        //    func createScaleAndFloatAction() -> SKAction {
        //        let scaleUp = SKAction.scale(to: 1.1, duration: 0.5) // Adjust the scale factor and duration as needed
        //        let floatUp = SKAction.moveBy(x: 0, y: frame.maxY - player.size.height / 25, duration: 0.5) // Adjust the height and duration as needed
        //        let wait = SKAction.wait(forDuration: 5) // Duration for how long the player stays floated
        //        let sequence = SKAction.sequence([scaleUp, floatUp, wait])
        //        return sequence
        //    }
        
        func setupASHJARWord() {
            let initialOpacity: CGFloat = 0.3 // Low opacity
            let fixedLetterWidth: CGFloat = 30.0 // Reduced width for each letter's position
            let letterSpacing: CGFloat = 5.0 // Reduced spacing between letters
            let startX: CGFloat = frame.minX + 20 // Adjust starting X position
            let baselineY: CGFloat = frame.maxY - fixedLetterWidth - 50 // Baseline Y position
            
            for (index, imageName) in letterImages.enumerated() {
                let letterNode = SKSpriteNode(imageNamed: imageName)
                // Position each letter based on its index and the fixed width with spacing
                letterNode.position = CGPoint(x: startX + (fixedLetterWidth + letterSpacing) * CGFloat(index), y: baselineY)
                letterNode.setScale(0.10) // Further reduced scale to make letters smaller
                letterNode.zPosition = 2
                letterNode.alpha = initialOpacity // Set low opacity initially
                addChild(letterNode)
                letterNodes.append(letterNode) // Store the reference to each letter node
            }
        }
        
        // Function to update the opacity of the collected letter image
        func collectLetter(letterIndex: Int) {
            if letterIndex < letterNodes.count {
                let collectedLetter = letterNodes[letterIndex]
                collectedLetter.alpha = 1.0 // Set the opacity to 0% when collected (letter disappears)
            }
        }
        
        func setupLetter(letterIndex: Int) {
            // Ensure the letterIndex is within bounds of the letterImages array
            let imageName = letterImages[letterIndex % letterImages.count]
            
            letter = SKSpriteNode(imageNamed: imageName)
            letter.position = CGPoint(x: frame.maxX + letter.size.width, y: frame.minY + letter.size.height )
            letter.setScale(0.3)
            letter.zPosition = 1
            letter.physicsBody = SKPhysicsBody(rectangleOf: letter.size)
            letter.physicsBody?.isDynamic = false
            letter.physicsBody?.categoryBitMask = PhysicsCategory.Obstacle
            letter.physicsBody?.contactTestBitMask = PhysicsCategory.Player
            letter.physicsBody?.collisionBitMask = PhysicsCategory.Player
            addChild(letter)
            
            // Move and remove the obstacle
            let moveAction = SKAction.moveBy(x: -frame.width * 2, y: 0, duration: obstacleSpeed)
            let removeAction = SKAction.removeFromParent()
            letter.run(SKAction.sequence([moveAction, removeAction]))
        }
        
        func generateRandomObstacle() {
            
            if spawntmr == true {
                setuptmr()
                self.spawntmr = false
                return
            }
            
            if spawnletter == true && ii < 6 {
                setupLetter(letterIndex: ii)
                self.spawnletter = false
                return
            }
            
            // Otherwise, generate a regular obstacle
            let obstacleType = Int.random(in: 1...3)
            
            switch obstacleType {
            case 1:
                setupCone()
            case 2:
                setupHole()
            case 3:
                setupBall()
            default:
                return
            }
            func setuptmr(){
                tmr = SKSpriteNode(imageNamed: "tmr")
                tmr.position = CGPoint(x: frame.maxX + tmr.size.width, y: frame.minY + tmr.size.height / 6)
                tmr.setScale(0.25)
                tmr.zPosition = 1
                tmr.physicsBody = SKPhysicsBody(rectangleOf: tmr.size)
                tmr.physicsBody?.isDynamic = false
                tmr.physicsBody?.categoryBitMask = PhysicsCategory.Obstacle
                tmr.physicsBody?.contactTestBitMask = PhysicsCategory.Player
                tmr.physicsBody?.collisionBitMask = PhysicsCategory.Player
                addChild(tmr)
                
                // Move and remove the obstacle
                let moveAction = SKAction.moveBy(x: -frame.width * 2, y: 0, duration: obstacleSpeed)
                let removeAction = SKAction.removeFromParent()
                tmr.run(SKAction.sequence([moveAction, removeAction]))
            }
        }
        
        func collectTmr() {
            // Remove tmr item from the scene
            tmr.removeFromParent()
            
            // Create textures for the animation
            let playtmrTexture1 = SKTexture(imageNamed: "playtmr")
            let playtmrTexture2 = SKTexture(imageNamed: "playtmr1")
            
            // Create the playtmrNode sprite
            let playtmrNode = SKSpriteNode(texture: playtmrTexture1)
            playtmrNode.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 60))
            playtmrNode.position = player.position
            playtmrNode.physicsBody?.categoryBitMask = PhysicsCategory.player2
            playtmrNode.physicsBody?.collisionBitMask = PhysicsCategory.Ground // Enable collision with ground
            playtmrNode.physicsBody?.contactTestBitMask = PhysicsCategory.Ground | PhysicsCategory.Coin // Allow contact with ground and coins
            playtmrNode.physicsBody?.isDynamic = true
            playtmrNode.physicsBody?.affectedByGravity = true // Enable gravity for jumping
            playtmrNode.physicsBody?.allowsRotation = false
            
            playtmrNode.zPosition = 5 // Ensure it's on top of other nodes
            playtmrNode.name = "playtmrNode" // Name the node for reference
            addChild(playtmrNode)
            
            // Set the player mode to tmr
            isPlayerInTmrMode = true
            
            // Create animation sequence
            let animateAction = SKAction.animate(with: [playtmrTexture1, playtmrTexture2], timePerFrame: 0.1)
            let repeatAction = SKAction.repeatForever(animateAction)
            playtmrNode.run(repeatAction)
            
            // Remove the player from the scene
            player.removeFromParent()
            
            // Collect coins during 15 seconds
            let wait15Seconds = SKAction.wait(forDuration: 5)
            
            // Coin collection action
            let tmrCollectCoinsAction = SKAction.run {
                self.collectCoinsForTmr(playtmrNode: playtmrNode)
            }
            let repeatCollectCoins = SKAction.repeatForever(SKAction.sequence([tmrCollectCoinsAction, SKAction.wait(forDuration: 0.1)]))
            playtmrNode.run(repeatCollectCoins)
            
            // Restore player after 15 seconds
            let restorePlayerAction = SKAction.run {
                self.addChild(self.player)
                
                // Restore the player's physics body and position
                self.player.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 60))
                self.player.physicsBody?.affectedByGravity = true
                self.player.physicsBody?.allowsRotation = false
                self.player.physicsBody?.categoryBitMask = PhysicsCategory.Player
                self.player.physicsBody?.contactTestBitMask = PhysicsCategory.Ground | PhysicsCategory.Obstacle | PhysicsCategory.Police | PhysicsCategory.Coin
                self.player.physicsBody?.collisionBitMask = PhysicsCategory.Ground | PhysicsCategory.Obstacle | PhysicsCategory.Police
                self.player.position = CGPoint(x: self.frame.midX, y: self.frame.minY + self.player.size.height / 2)
                self.player.setScale(0.8)
                
                // Re-run the player's animation
                let animateAction = SKAction.animate(with: self.playerTextures, timePerFrame: 0.1)
                let repeatAction = SKAction.repeatForever(animateAction)
                self.player.run(repeatAction)
                
                // Set the player mode to not tmr
                self.isPlayerInTmrMode = false
            }
            
            let hidePlaytmrAction = SKAction.run {
                playtmrNode.removeFromParent()
            }
            
            let sequenceHide = SKAction.sequence([wait15Seconds, restorePlayerAction, hidePlaytmrAction])
            run(sequenceHide)
            
            
            
        }
        
        
        // Function to collect coins
        func collectCoins(playtmrNode: SKSpriteNode) {
            for node in self.children {
                if let coin = node as? SKSpriteNode, coin.physicsBody?.categoryBitMask == PhysicsCategory.Coin {
                    // Check if playtmrNode is close to the coin
                    if playtmrNode.frame.intersects(coin.frame) {
                        // Remove the coin and update score or perform other logic
                        coin.removeFromParent()
                        if isPlayerInTmrMode {
                            collectCoin()
                            
                            
                            func collectCoin() {
                                // Add your coin collection logic here, e.g., updating score or coin counter
                                meterValue += 1
                                meter.text = "ريـال: \(meterValue)"
                                
                                // Function to collect coins
                                func collectCoins(playtmrNode: SKSpriteNode) {
                                    for node in self.children {
                                        if let coin = node as? SKSpriteNode, coin.physicsBody?.categoryBitMask == PhysicsCategory.Coin {
                                            // Check if playtmrNode is close to the coin
                                            if playtmrNode.frame.intersects(coin.frame) {
                                                // Remove the coin and update score or perform other logic
                                                coin.removeFromParent()
                                                if isPlayerInTmrMode {
                                                    collectCoin()
                                                    
                                                    
                                                    func collectCoin() {
                                                        // Add your coin collection logic here, e.g., updating score or coin counter
                                                        meterValue += 1
                                                        meter.text = "ريـال: \(meterValue)"
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
        }
        
        // Function to collect coins
        func collectCoinsForTmr(playtmrNode: SKSpriteNode) {
            for node in self.children {
                if let coin = node as? SKSpriteNode, coin.physicsBody?.categoryBitMask == PhysicsCategory.Coin {
                    // Check if playtmrNode is close to the coin
                    if playtmrNode.frame.intersects(coin.frame) {
                        // Remove the coin and update score or perform other logic
                        coin.removeFromParent()
                        
                        // Play coin collection sound
                        let coinSoundAction = SKAction.playSoundFileNamed("coin", waitForCompletion: false)
                        run(coinSoundAction)
                        
                        // Update meter value in tmr mode
                        if isPlayerInTmrMode {
                            meterValue += 1
                            meter.text = "ريـال: \(meterValue)"
                        }
                    }
                }
            }
        }
        
        func setupHole() {
            hole = SKSpriteNode(imageNamed: "hole")
            hole.position = CGPoint(x: frame.maxX + hole.size.width, y: frame.minY + hole.size.height / 3 - 25)
            hole.setScale(0.5)
            hole.zPosition = 1
            hole.physicsBody = SKPhysicsBody(rectangleOf: hole.size)
            hole.physicsBody?.isDynamic = false
            hole.physicsBody?.categoryBitMask = PhysicsCategory.Obstacle
            hole.physicsBody?.contactTestBitMask = PhysicsCategory.Player
            hole.physicsBody?.collisionBitMask = PhysicsCategory.Player
            addChild(hole)
            
            // Move and remove the obstacle
            let moveAction = SKAction.moveBy(x: -frame.width * 2, y: 0, duration: obstacleSpeed)
            let removeAction = SKAction.removeFromParent()
            hole.run(SKAction.sequence([moveAction, removeAction]))
        }
        
        
        
        
        func setupCone() {
            cone = SKSpriteNode(imageNamed: "con")
            cone.position = CGPoint(x: frame.maxX + cone.size.width, y: frame.minY + cone.size.height / 10)
            cone.setScale(0.20)
            cone.zPosition = 1
            cone.physicsBody = SKPhysicsBody(rectangleOf: cone.size)
            cone.physicsBody?.isDynamic = false
            cone.physicsBody?.categoryBitMask = PhysicsCategory.Obstacle
            cone.physicsBody?.contactTestBitMask = PhysicsCategory.Player
            cone.physicsBody?.collisionBitMask = PhysicsCategory.Player
            addChild(cone)
            
            // Move and remove the obstacle
            let moveAction = SKAction.moveBy(x: -frame.width * 2, y: 0, duration: obstacleSpeed)
            let removeAction = SKAction.removeFromParent()
            cone.run(SKAction.sequence([moveAction, removeAction]))
        }
        
        func setupBall() {
            ball = SKSpriteNode(imageNamed: "ball")
            ball.position = CGPoint(x: frame.maxX + ball.size.width, y: frame.minY + ball.size.height / 6)
            ball.setScale(0.15)
            ball.zPosition = 1
            
            // Configure the physics body for bouncing
            ball.physicsBody = SKPhysicsBody(circleOfRadius: ball.size.width / 2)
            ball.physicsBody?.isDynamic = true
            ball.physicsBody?.affectedByGravity = false
            ball.physicsBody?.restitution = 0.8  // Adjust this value to control the bounciness
            ball.physicsBody?.friction = 0.2
            ball.physicsBody?.linearDamping = 0.2
            ball.physicsBody?.categoryBitMask = PhysicsCategory.Obstacle
            ball.physicsBody?.contactTestBitMask = PhysicsCategory.Player
            ball.physicsBody?.collisionBitMask = PhysicsCategory.Player
            
            addChild(ball)
            
            // Create a move action to move the ball across the screen
            let moveAction = SKAction.moveBy(x: -frame.width * 2, y: 0, duration: obstacleSpeed)
            
            // Make the ball bounce up and down while moving
            let bounceAction = SKAction.sequence([
                SKAction.moveBy(x: 0, y: 100, duration: 0.5),
                SKAction.moveBy(x: 0, y: -100, duration: 0.5)
            ])
            
            // Rotate the ball while it moves
            let rotateAction = SKAction.rotate(byAngle: CGFloat.pi, duration: 5.0)
            
            // Group the bounce, move, and rotate actions together
            let combinedAction = SKAction.group([moveAction, SKAction.repeatForever(bounceAction), rotateAction])
            
            let removeAction = SKAction.removeFromParent()
            ball.run(SKAction.sequence([combinedAction, removeAction]))
        }
        
        
        
        //    func setupBall() {
        //        ball = SKSpriteNode(imageNamed: "ball")
        //        ball.position = CGPoint(x: frame.maxX + ball.size.width, y: frame.minY + ball.size.height / 6)
        //        ball.setScale(0.15)
        //        ball.zPosition = 1
        //        ball.physicsBody = SKPhysicsBody(rectangleOf: ball.size)
        //        ball.physicsBody?.isDynamic = false
        //        ball.physicsBody?.categoryBitMask = PhysicsCategory.Obstacle
        //        ball.physicsBody?.contactTestBitMask = PhysicsCategory.Player
        //        ball.physicsBody?.collisionBitMask = PhysicsCategory.Player
        //        addChild(ball)
        //
        //        // Move and remove the obstacle
        //        let moveAction = SKAction.moveBy(x: -frame.width * 2, y: 0, duration: 5.0)
        //        let rotateAction = SKAction.rotate(byAngle: 180, duration: 5.0)
        //        let removeAction = SKAction.removeFromParent()
        //        ball.run(SKAction.sequence([moveAction, rotateAction, removeAction]))
        //    }
        
        func playerFallsIntoHole() {
            // Disable player controls during the fall
            player.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
            player.physicsBody?.isDynamic = false
            
            // Falling animation: scale down and move down into the hole
            let scaleDown = SKAction.scale(to: 0.1, duration: 0.5)
            let moveDown = SKAction.moveBy(x: 0, y: -50, duration: 0.5)  // Adjust the Y value as needed
            let rotate = SKAction.rotate(byAngle: .pi / 2, duration: 0.5)  // Rotate 90 degrees
            let fallSequence = SKAction.group([scaleDown, moveDown, rotate])
            
            // Trigger the fall animation and remove the player from the scene after falling
            player.run(fallSequence) {
                self.player.removeFromParent()  // You can handle the game over logic here
                self.gameOver()  // Call your game over function
            }
        }
        
        func setupPolice() {
            // Load police textures
            for i in 1...6 { // Assuming 4 textures for walking animation
                let texture = SKTexture(imageNamed: "policee\(i)")
                policeTextures.append(texture)
            }
            
            police = SKSpriteNode(texture: policeTextures[0])
            police.setScale(1.0)
            police.position = CGPoint(x: frame.midX - 200, y: player.position.y) // Position slightly to the left of the player
            police.zPosition = 5
            police.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 50, height: 80)) // Same size as player
            police.physicsBody?.isDynamic = false // Make sure the police does not move
            police.physicsBody?.categoryBitMask = PhysicsCategory.Police // Use the new category
            police.physicsBody?.contactTestBitMask = PhysicsCategory.Player
            police.physicsBody?.collisionBitMask = PhysicsCategory.Player
            addChild(police)
            
            // Animate the police
            let animateAction = SKAction.animate(with: policeTextures, timePerFrame: 0.1)
            let repeatAction = SKAction.repeatForever(animateAction)
            police.run(repeatAction)
        }
        
        
        
        func setupCoin() {
            // Load coin textures
            for i in 1...11 {
                let texture = SKTexture(imageNamed: "coin\(i)")
                coinTextures.append(texture)
            }
        }
        
        func setupMeter() {
            // Add animated coin
            //        let coin = SKSpriteNode(texture: coinTextures[0]) // Start with the first texture
            //        coin.setScale(2.0)
            //        coin.position = CGPoint(x: frame.midX - 50, y: frame.midY + 50) // Position it appropriately
            //        addChild(coin)
            //
            //        // Animate the coin
            //        let animateAction = SKAction.animate(with: coinTextures, timePerFrame: 0.1)
            //        let repeatAction = SKAction.repeatForever(animateAction)
            //        coin.run(repeatAction)
            meter = SKLabelNode(text: "ريـال 0")
            meter.fontName = "Paxalah"
            meter.fontSize = 24
            meter.fontColor = UIColor.darkGray
            meter.position = CGPoint(x: frame.maxX - 140, y: frame.maxY - 60)
            meter.zPosition = 2
            addChild(meter)
        }
        
        func startCoinGeneration() {
            coinGenerationTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                self.spawnCoin()
            }
        }
        
        func spawnCoin() {
            let coin = SKSpriteNode(texture: coinTextures[0])
            coin.setScale(1.70)
            //        coin.position = CGPoint(x: frame.maxX + coin.size.width, y: CGFloat.random(in: frame.minY + 50...frame.maxY - 180))
            let lowerBound = frame.minY + 50
            let upperBound = frame.minY + player.size.height * 1.5
            
            // Ensure lowerBound is less than or equal to upperBound
            if lowerBound <= upperBound {
                coin.position = CGPoint(x: frame.maxX + coin.size.width, y: CGFloat.random(in: lowerBound...upperBound))
            } else {
                // Handle the case where bounds are invalid, possibly by setting a default value
                coin.position = CGPoint(x: frame.maxX + coin.size.width, y: lowerBound)
            }
            
            coin.zPosition = 1
            coin.physicsBody = SKPhysicsBody(rectangleOf: coin.size)
            coin.physicsBody?.isDynamic = false
            coin.physicsBody?.categoryBitMask = PhysicsCategory.Coin
            coin.physicsBody?.contactTestBitMask = PhysicsCategory.Player | PhysicsCategory.player2
            coin.physicsBody?.collisionBitMask = PhysicsCategory.Player | PhysicsCategory.player2
            addChild(coin)
            
            // Animate the coin
            let animateAction = SKAction.animate(with: coinTextures, timePerFrame: 0.1)
            let repeatAction = SKAction.repeatForever(animateAction)
            coin.run(repeatAction)
            
            // Move coin to the left
            let moveAction = SKAction.moveBy(x: -frame.width - coin.size.width, y: 0, duration: obstacleSpeed)
            let removeAction = SKAction.removeFromParent()
            let sequence = SKAction.sequence([moveAction, removeAction])
            coin.run(sequence)
        }
        
        
        // Function to collect coins
        func collectCoin(contact: SKPhysicsContact) {
            let coinNode: SKSpriteNode?
            
            if contact.bodyA.categoryBitMask & PhysicsCategory.Coin != 0 {
                coinNode = contact.bodyA.node as? SKSpriteNode
            } else if contact.bodyB.categoryBitMask & PhysicsCategory.Coin != 0 {
                coinNode = contact.bodyB.node as? SKSpriteNode
                setupCoinSound()
            } else {
                coinNode = nil
            }
            
            if let coin = coinNode {
                // Update meter value for both tmr mode and normal mode
                meterValue += 1
                meter.text = "ريـال: \(meterValue)"
                
                // Remove the coin from the scene
                coin.removeFromParent()
                
            }
        }
        
        
        func setupCoffeeCups() {
            for i in 0..<3 {
                let coffeeCup = SKSpriteNode(imageNamed: "coffeeCupFull")
                coffeeCup.position = CGPoint(x: frame.minX + CGFloat(50 + i * 60), y: frame.maxY - 50)
                coffeeCup.zPosition = 2
                addChild(coffeeCup)
                coffeeCups.append(coffeeCup)
            }
        }
        
        override func update(_ currentTime: TimeInterval) {
            
            
            // Calculate the time since the last frame
            if let lastUpdateTime = lastUpdateTime {
                let deltaTime = currentTime - lastUpdateTime
                elapsedTime += deltaTime
                elapsedTime2 += deltaTime
                
            }
            
            // Update lastUpdateTime
            lastUpdateTime = currentTime
            
            // Check if 15 seconds have passed
            if elapsedTime >= firstInterval {
                print("15 seconds have passed")
                // Perform actions here
                spawntmr = true
                // Reset the timer or continue counting based on your needs
                elapsedTime -= firstInterval  // Continue counting from the remaining time
            }
            
            if elapsedTime2 >= secondInterval {
                print("20 seconds have passed")
                // Perform actions here
                spawnletter = true
                // Reset the timer or continue counting based on your needs
                elapsedTime2 -= secondInterval  // Continue counting from the remaining time
            }
            
            
            for i in 0..<backgrounds.count {
                backgrounds[i].position.x -= scrollSpeed
                
                // Check if the background has moved off the screen
                if backgrounds[i].position.x <= -backgrounds[i].size.width / 2 {
                    let previousIndex = (i == 0) ? backgrounds.count - 1 : i - 1
                    backgrounds[i].position.x = backgrounds[previousIndex].position.x + backgrounds[previousIndex].size.width
                }
            }
            //        // Background scrolling
            //        background1.position.x -= scrollSpeed
            //        background2.position.x -= scrollSpeed
            //        background3.position.x -= scrollSpeed
            //
            //        // Reset background positions
            //        if background1.position.x <= -background1.size.width {
            //            background1.position.x = background3.position.x + background3.size.width
            //        }
            //
            //        if background2.position.x <= -background2.size.width {
            //            background2.position.x = background1.position.x + background1.size.width
            //        }
            //
            //        if background3.position.x <= -background3.size.width {
            //            background3.position.x = background2.position.x + background2.size.width
            //        }
        }
        
        private var lastUpdateTime: TimeInterval?
        
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            
            //        for touch in touches {
            //            let location = touch.location(in: self)
            //            let node = self.atPoint(location)
            //
            //            if node.name == "pauseButton" {
            //                // إيقاف الحركة في اللعبة
            //                self.isPaused = true
            //
            //                // إظهار صفحة التوقف (Pause Page)
            //                let pausePage = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.8), size: self.size)
            //                pausePage.position = CGPoint(x: self.frame.midX, y: self.frame.midY)
            //                pausePage.zPosition = 20
            //                pausePage.name = "pausePage"
            //                self.addChild(pausePage)
            //
            //                // إضافة نص "Paused"
            //                let pausedLabel = SKLabelNode(text: "Paused")
            //                pausedLabel.fontName = "Paxalah"
            //                pausedLabel.fontSize = 40
            //                pausedLabel.fontColor = UIColor.white
            //                pausedLabel.position = CGPoint(x: self.frame.midX, y: self.frame.midY + 20)
            //                pausedLabel.zPosition = 21
            //                pausePage.addChild(pausedLabel)
            //
            //                // إضافة زر "Resume"
            //                let resumeButton = SKSpriteNode(imageNamed: "resumeButton")
            //                resumeButton.setScale(0.45)
            //                resumeButton.position = CGPoint(x: frame.midX, y: frame.midY - 50)
            //                resumeButton.zPosition = 2
            //
            //                resumeButton.name = "resumeButton"
            //                pausePage.addChild(resumeButton)
            //
            //            } else if node.name == "resumeButton" {
            //                // إعادة تشغيل اللعبة وإزالة صفحة التوقف عند الضغط على زر "Resume"
            //                if let pausePage = self.childNode(withName: "pausePage") {
            //                    pausePage.removeFromParent()
            //                }
            //                self.isPaused = false // استئناف الحركة في اللعبة
            //            }
            //        }
            
            
            if isPlayerOnGround {
                player.physicsBody?.applyImpulse(CGVector(dx: 0, dy: jumpImpulse))
                setupJumpSound()
                isPlayerOnGround = false
            }
            
            for touch in touches {
                let location = touch.location(in: self)
                let node = atPoint(location)
                
                if node.name == "playAgainButton" {
                    // Restart the game
                    let newScene = GameScene(size: self.size)
                    newScene.scaleMode = self.scaleMode
                    let transition = SKTransition.fade(withDuration: 0.5)
                    self.view?.presentScene(newScene, transition: transition)
                }
            }
            
            
            
            for touch in touches {
                let location = touch.location(in: self)
                let node = atPoint(location)
                if node.name == "exitButton" {
                    
                    let newScene = MainMenuScene(size: self.size)
                    newScene.scaleMode = self.scaleMode
                    let transition = SKTransition.fade(withDuration: 0.5)
                    self.view?.presentScene(newScene, transition: transition)
                }
            }
            
            
            
            for touch in touches {
                let location = touch.location(in: self)
                let node = atPoint(location)
                if node.name == "playingresumed" {
                    
                    self.isPaused = false
                    
                    self.playingresumed.removeFromParent()
                    self.exitButton.removeFromParent()
                    self.resumeButton.removeFromParent()
                    
                    // إزالة زر "Resume" عند الضغط عليه وإعادة إظهار زر "Pause"
                    
                    
                    if let pauseButton = self.childNode(withName: "pauseButton") as? SKSpriteNode {
                        pauseButton.isHidden = false
                    }
                }
            }
            
            //        for touch in touches {
            //            let location = touch.location(in: self)
            //            let nodesAtPoint = self.nodes(at: location)
            //
            //            for node in nodesAtPoint {
            //                if node.name == "pauseButton" {
            //                    showPausePage()
            //                } else if node.name == "resumeButton" {
            //                    hidePausePage()
            //                }
            //            }
            //        }
            
            if let touch = touches.first {
                let location = touch.location(in: self)
                if let node = self.atPoint(location) as? SKSpriteNode {
                    if node.name == "pauseButton" {
                        
                        playingresumed = SKLabelNode(text: "اكمل اللعب")
                        playingresumed.fontName = "Paxalah"
                        playingresumed.fontSize = 12
                        playingresumed.position = CGPoint(x: frame.midX - 3, y: frame.midY + 7)
                        playingresumed.fontColor = UIColor.white
                        playingresumed.zPosition = 22
                        playingresumed.name = "playingresumed"
                        self.addChild(playingresumed)
                        
                        
                        exitButton = SKLabelNode(text: "خروج")
                        exitButton.fontName = "Paxalah"
                        exitButton.fontSize = 12
                        exitButton.position = CGPoint(x: frame.midX - 3, y: frame.midY - 30)  // ضع الزر في الموضع المناسب
                        exitButton.fontColor = UIColor.white
                        exitButton.zPosition = 22
                        exitButton.name = "exitButton"  // تعيين اسم للزر
                        self.addChild(exitButton)
                        
                        // إضافة زر "Resume" مباشرةً عند الضغط على زر "Pause"
                        resumeButton = SKSpriteNode(imageNamed: "resumeButton")
                        resumeButton.setScale(0.45)
                        resumeButton.position = CGPoint(x: frame.midX, y: frame.midY) // ضع الزر في الموقع المناسب
                        resumeButton.zPosition = 21
                        resumeButton.name = "resumeButton"
                        self.addChild(resumeButton)
                        
                        // إخفاء زر "Pause"
                        node.isHidden = true
                        
                        self.isPaused = true
                        
                    } else if node.name == "playingresumed" {
                        self.isPaused = false
                        
                        self.playingresumed.removeFromParent()
                        self.exitButton.removeFromParent()
                        
                        // إزالة زر "Resume" عند الضغط عليه وإعادة إظهار زر "Pause"
                        node.removeFromParent()
                        
                        if let pauseButton = self.childNode(withName: "pauseButton") as? SKSpriteNode {
                            pauseButton.isHidden = false
                        }
                        
                    }
                }
            }
            
        }
        
        
        func togglePause() {
            if self.isPaused {
                // استئناف اللعبة
                self.isPaused = false
            } else {
                // إيقاف اللعبة
                self.isPaused = true
            }
        }
        
        func hidePausePage() {
            // استئناف اللعبة
            self.isPaused = false
            
            // إزالة شاشة الإيقاف
            if let pausePage = self.childNode(withName: "pausePage") {
                pausePage.removeFromParent()
            }
        }
        
        func showPausePage() {
            // إيقاف اللعبة
            self.isPaused = true
            
            // إنشاء شاشة الإيقاف
            
        }
        
        func didBegin(_ contact: SKPhysicsContact) {
            let firstBody = contact.bodyA
            let secondBody = contact.bodyB
            
            if (firstBody.categoryBitMask & PhysicsCategory.Player != 0 && secondBody.categoryBitMask & PhysicsCategory.Ground != 0) ||
                (firstBody.categoryBitMask & PhysicsCategory.Ground != 0 && secondBody.categoryBitMask & PhysicsCategory.Player != 0) {
                isPlayerOnGround = true
            }
            
            // Handle collision with obstacles
            if (firstBody.categoryBitMask & PhysicsCategory.Player != 0 && secondBody.categoryBitMask & PhysicsCategory.Obstacle != 0) ||
                (firstBody.categoryBitMask & PhysicsCategory.Obstacle != 0 && secondBody.categoryBitMask & PhysicsCategory.Player != 0) {
                
                
                if secondBody.node == tmr || firstBody.node == tmr {
                    
                    collectTmr()
                    return
                    
                }
                
                
                if secondBody.node == ball || firstBody.node == ball {
                    
                    return
                    
                }
                // Check if the obstacle is the hole
                if secondBody.node == hole || firstBody.node == hole {
                    
                    playerFallsIntoHole()
                }
                
                
                if secondBody.node == cone || firstBody.node == cone  {
                    
                    isObstacleHit = true
                    loseLife()
                }
                if secondBody.node == letter || firstBody.node == letter  {
                    
                    collectLetter(letterIndex: ii)
                    ii+=1
                    letter.removeFromParent()
                    
                }
                
                
            }
            
            
            
            // Handle collision with police
            if (firstBody.categoryBitMask & PhysicsCategory.Player != 0 && secondBody.categoryBitMask & PhysicsCategory.Police != 0) ||
                (firstBody.categoryBitMask & PhysicsCategory.Police != 0 && secondBody.categoryBitMask & PhysicsCategory.Player != 0) {
                
                gameOver()
            }
            
            // Handle collision with coin
            if (firstBody.categoryBitMask & PhysicsCategory.Player != 0 && secondBody.categoryBitMask & PhysicsCategory.Coin != 0) ||
                (firstBody.categoryBitMask & PhysicsCategory.Coin != 0 && secondBody.categoryBitMask & PhysicsCategory.Player != 0) {
                collectCoin(contact: contact)
            }
            
            
            // Handle collision with coin
            if (firstBody.categoryBitMask & PhysicsCategory.player2 != 0 && secondBody.categoryBitMask & PhysicsCategory.Coin != 0) ||
                (firstBody.categoryBitMask & PhysicsCategory.Coin != 0 && secondBody.categoryBitMask & PhysicsCategory.player2 != 0) {
                collectCoin(contact: contact)
            }
        }
        
        func didEnd(_ contact: SKPhysicsContact) {
            let firstBody = contact.bodyA
            let secondBody = contact.bodyB
            
            // Reset the obstacle hit flag when the contact ends
            if (firstBody.categoryBitMask & PhysicsCategory.Player != 0 && secondBody.categoryBitMask & PhysicsCategory.Obstacle != 0) ||
                (firstBody.categoryBitMask & PhysicsCategory.Obstacle != 0 && secondBody.categoryBitMask & PhysicsCategory.Player != 0) {
                isObstacleHit = false
            }
        }
        
        var isObstacleHit = false // Flag to track if an obstacle collision has been processed
        
        func loseLife() {
            if lives > 0 {
                lives -= 1
                coffeeCups[lives].texture = SKTexture(imageNamed: "coffeeCupEmpty") // Update the coffee cup to the empty image
                coffeeCups[lives].alpha = 0.5
                if MainMenuScene.nosound != true{
                    let loseLifeSoundAction = SKAction.playSoundFileNamed("coffe.wav", waitForCompletion: false)
                    run(loseLifeSoundAction)
                }
            }
            
            if lives <= 0 {
                gameOver()
            }
        }
        
        func gameOver() {
            
            //       self.removeAction(: <#T##String#>)
            
            setupGameOverSound()
            if let pauseButton = self.childNode(withName: "pauseButton") as? SKSpriteNode {
                pauseButton.isHidden = true
            }
            
            let gameOverLabel2 = SKLabelNode(text: meter.text)
            gameOverLabel2.fontName = "Paxalah"
            gameOverLabel2.fontSize = 20
            gameOverLabel2.fontColor = UIColor.black
            gameOverLabel2.position = CGPoint(x: frame.midX + 10, y: frame.midY - -30 )
            gameOverLabel2.zPosition = 3
            addChild(gameOverLabel2)
            
            
            let gameover = SKSpriteNode(imageNamed: "gameover")
            gameover.setScale(0.45)
            gameover.position = CGPoint(x: frame.midX, y: frame.midY - 50)  // رفع الصورة إلى أعلى
            gameover.zPosition = 2
            addChild(gameover)
            
            
            // Add a "Play Again" button
            let playAgainLabel = SKLabelNode(text: "العب مجددا")
            playAgainLabel.fontName = "Paxalah"
            playAgainLabel.fontSize = 12
            playAgainLabel.position = CGPoint(x: frame.midX - 3, y: frame.midY - 6)
            playAgainLabel.fontColor = UIColor.white
            playAgainLabel.zPosition = 3
            playAgainLabel.name = "playAgainButton"
            self.addChild(playAgainLabel)
            
            
            let exitButton = SKLabelNode(text: "خروج")
            exitButton.fontName = "Paxalah"
            exitButton.fontSize = 12
            exitButton.position = CGPoint(x: frame.midX - 3, y: frame.midY - 50)  // ضع الزر في الموضع المناسب
            exitButton.fontColor = UIColor.white
            exitButton.zPosition = 3
            exitButton.name = "exitButton"  // تعيين اسم للزر
            self.addChild(exitButton)
            
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                
                
                self.isPaused = true
            }
            
        }
        
        func setupGameOverSound() {
            // Load the sound file and create an SKAction
            
            let GameOver = SKAction.playSoundFileNamed("GameOver", waitForCompletion: false)
            
            // Repeat the sound action continuously
            //        jumpSoundAction = SKAction.repeatForever(jumpSound)
            
            // Play the sound action
            run(GameOver)
        }
        
    }
