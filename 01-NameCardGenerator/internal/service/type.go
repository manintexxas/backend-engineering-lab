
package service

// State represents the derived lifecycle state of a name card.
// State is not stored as a column in the database.
type State string

const (
	StateNewCard State = "NEW CARD"
	StateRenewed State = "RENEWED"
	StateExpired State = "EXPIRED"
	StateRecovery State = "RECOVERY"
)

// Race represents the race category of a name card.
type Race string

const (
	RaceHuman    Race = "HUMAN"
	RaceDwarf    Race = "DWARF"
	RaceOrc      Race = "ORC"
	RaceDragon   Race = "DRAGON"
	RaceWitch    Race = "WITCH"
	RaceNotSay   Race = "PREFER NOT TO SAY"
)

// Address represents the address category of a name card.
type Address string

const (
	AddressCentral Address = "UTOPIA CITY, CENTRAL"
	AddressNorth   Address = "UTOPIA CITY, NORTH"
	AddressEast    Address = "UTOPIA CITY, EAST"
	AddressWest    Address = "UTOPIA CITY, WEST"
	AddressSouth   Address = "UTOPIA CITY, SOUTH"
)

// Gender represents the gender category of a name card.
type Gender string

const (
	GenderMale   Gender = "MALE"
	GenderFemale Gender = "FEMALE"
	GenderNotSay Gender = "PREFER NOT TO SAY"
)

// Name and Quote represent user-provided text.
type (
	Name  string
	Quote string
)

// ProgramID represents the public identifier of a name card.
type ProgramID string

