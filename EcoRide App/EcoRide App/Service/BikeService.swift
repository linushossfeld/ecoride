//
//  BikeService.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import Foundation

final class BikeService {
    
    /*
     In dieser Klasse soll die Akkuberechnung stattfinden.
     Die gesamte Stromaufnahme setzt sich zusammen aus Steigung (Ps), Reibung (Pf) und (Luft)Wiederstand (Pr), also:
     P = Ps + Pf + Pr
     
     Ps ergibt sich durch die Schwerkraft auf der Schrägen * der Geschwindigkeit
     Die Schwerkraft auf der Schrägen ergibt sich durch Masse * Gravitation (9,81 m/s) * Steigungswinkel
     Ps = m * g * s * v
        = m * 9.81 * s * v
     
     Pf ergibt sich durch die Reibung der Reifen * Masse * Gravitation * Geschwindigkeit. Da wir von einem konstantem Druck ausgehen, kann die Reifenreibung als konstant angesehen werden (zwischen 0.001 und 0.002)
     Pf = Cr * m * g * v
        = 0.0015 * m * 9.81 * v
     
     Pr ergibt sich aus dem halben Zugkoeffizienten * Luftdichte * Der Luft ausgesetzen Fläche (Fahrrad + Fahrer) * Geschwindigkeit^3. Zugkoeffizient und Fläche ändern sich nicht, wodurch wir sie auf einen durchschnittlichen Wert von 0,5m2 und 0,7 setzen können. Die Luftdichte kann direkt von Wetterdaten bezogen werden oder aus diesen berechnet werden.
     
     Pr = 1/2 * Cd * p * A * v^3
        = 1/2 * 0,7 * p * 0,5 * v^3
        = 0,35 * p * 0,5 * v^3
     
     Wichtig ist zudem von einem festen unterstützungsmodus auszugehen. Bei Cowboy z.B. den Eco-Modus. Wenn ein Adaptive Modus (Cowboy) oder ähnliches zur Verfügung steht, sollte die Formel so umgebaut werden, dass Steigung nicht mehr berücksichtigt wird. Der Summand Ps also zu v verinfacht wird.
     
     */
}
