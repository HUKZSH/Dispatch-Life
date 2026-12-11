# Dispatch Life

Jobs, car showrooms and a garage for GTA VI story mode on Larp. Made by HUKZSH.

It is a single DLL with its own menu on F4. You don't need a mod menu or any other mod to run it.

## Install

1. Close the game and back up your saves.
2. Download the `DispatchLife` ZIP from the [latest release](../../releases/latest) and extract it.
3. Copy `hid.dll` into Larp's `bin` folder, next to `larp.exe`. Keep the file name, it won't load under another one.
4. Start the game, load into story mode and press F4.

To remove it, close the game and delete `hid.dll`. Your progress is in `bin\DispatchLife`, so delete that folder too if you don't want to keep it.

## Controls

| Key | Action |
|---|---|
| F4 | Open or close the menu |
| Arrow keys | Move |
| Enter | Select |
| Backspace | Back |
| D-pad Right | Buy a showroom car, take or hand over a pizza |

Buying from a showroom and the pizza job need a controller. Everything in the menu works with the keyboard.

## What's in the menu

### Jobs

| Job | What you do |
|---|---|
| Taxi Driver | Pick up a passenger, who rides with you and gets out at their stop |
| Pizza Delivery | Choose a restaurant, take the pizza from the staff and hand it to the customer |
| Mail Carrier | A round of 4 addresses, each one paid |
| Truck Driver | Long hauls between the cities, with the best pay |
| Car Delivery | Drive a customer's car to the workshop |

- Every job has its own outfit. You get your own clothes back when you end the shift.
- A company vehicle is brought to you for the taxi, pizza, mail and truck jobs.
- Arriving on time adds a 10% tip. Arriving late halves the pay.
- You level up every 5 rounds, and each level raises that job's pay by 8%, up to level 10.
- If you die, the shift goes on with the same order and the same destination.
- End Shift stops the job. Change Destination gives you another stop if you can't reach one.

### Car Dealers

- Three showrooms, all marked on the map: Vice City Casino Lot, Leonida Auto World and Whisler Motorsport.
- Pick one in the menu to get a route to it.
- 8 cars in each, and the stock changes every real day.
- A salesman greets you and walks with you while you look around.
- You pay with your in-game money and drive the car off the lot.
- Boats, planes and helicopters are sold from the menu.

### My Garage

- Keeps everything you buy.
- Have a vehicle brought to you, or sell it for 60% of its price.
- Paint and upgrades are not saved. A vehicle always comes back stock.

### Settings

- Pay Multiplier, from x0.5 to x10.
- Turn the job panel on or off.

## Known issues

- It is made for one version of the game. After a game update it should turn itself off until I update it, and `log.txt` will say why.
- The DLL isn't signed, so your antivirus may flag it.
- Only tested on NVIDIA cards so far. If you're on AMD, let me know how it goes.

It works next to Menyoo DX12 3.1.4. Use it in story mode only.

## Reporting a bug

Open an issue, say what you were doing, and attach `bin\DispatchLife\log.txt`.

## License

Free for personal use. Please don't upload it anywhere else, sell it, change it or say you made it. Share the link to this page instead. Videos and screenshots are welcome. The full terms are in [LICENSE.txt](LICENSE.txt).

This page is the only official download.

## Credits

Many of the game addresses were first learned from the table that comes with Menyoo DX12. No Menyoo files are included.

Not affiliated with Rockstar Games, Larp or Menyoo.
